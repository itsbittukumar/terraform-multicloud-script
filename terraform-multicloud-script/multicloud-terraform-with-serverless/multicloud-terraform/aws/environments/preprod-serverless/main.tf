locals {
  command = var.use_demo_app ? ["python3", "-c", file("${path.module}/demo.py")] : []
}

module "network" {
  source                  = "../../modules/network"
  name                    = var.name
  vpc_cidr                = var.vpc_cidr
  subnets                 = var.subnets
  flow_log_retention_days = var.log_retention_days
}

module "security" {
  source       = "../../modules/security"
  name         = var.name
  vpc_id       = module.network.vpc_id
  vpc_cidr     = var.vpc_cidr
  allowed_cidr = var.allowed_cidr
  web_port     = var.web_port
  app_port     = var.app_port
  db_port      = var.db_port
  cspm_test    = var.cspm_test
}

module "database" {
  source                = "../../modules/database"
  name                  = var.name
  subnet_ids            = module.network.subnet_ids["db"]
  security_group_id     = module.security.sg_ids["db"]
  port                  = var.db_port
  engine_version        = var.db_engine_version
  instance_class        = var.db_instance_class
  storage_gb            = var.db_storage_gb
  backup_retention_days = var.db_backup_retention_days
}

module "public_lb" {
  source            = "../../modules/loadbalancer"
  name              = "${var.name}-web"
  internal          = false
  target_type       = "ip"
  port              = var.web_port
  vpc_id            = module.network.vpc_id
  subnet_ids        = module.network.subnet_ids["public"]
  security_group_id = module.security.sg_ids["public_lb"]
  health_check_path = var.health_check_path
  depends_on        = [module.network]
}

module "internal_lb" {
  source            = "../../modules/loadbalancer"
  name              = "${var.name}-app"
  internal          = true
  target_type       = "ip"
  port              = var.app_port
  vpc_id            = module.network.vpc_id
  subnet_ids        = module.network.subnet_ids["app"]
  security_group_id = module.security.sg_ids["internal_lb"]
  health_check_path = var.health_check_path
}

module "serverless" {
  source             = "../../modules/serverless"
  name               = var.name
  region             = var.region
  log_retention_days = var.log_retention_days
  services = {
    web = {
      image             = var.web_image
      command           = local.command
      port              = var.web_port
      cpu               = var.cpu
      memory            = var.memory
      count             = var.web_count
      subnet_ids        = module.network.subnet_ids["web"]
      security_group_id = module.security.sg_ids["web"]
      target_group_arn  = module.public_lb.target_group_arn
      env = {
        TIER_NAME = "web"
        TIER_PORT = tostring(var.web_port)
        UPSTREAM  = "http://${module.internal_lb.dns_name}:${var.app_port}"
      }
    }
    app = {
      image             = var.app_image
      command           = local.command
      port              = var.app_port
      cpu               = var.cpu
      memory            = var.memory
      count             = var.app_count
      subnet_ids        = [module.network.subnet_ids["app"][0]]
      security_group_id = module.security.sg_ids["app"]
      target_group_arn  = module.internal_lb.target_group_arn
      env = {
        TIER_NAME = "app"
        TIER_PORT = tostring(var.app_port)
        DB_HOST   = module.database.address
        DB_PORT   = tostring(var.db_port)
      }
    }
  }
  depends_on = [module.network, module.public_lb, module.internal_lb]
}
