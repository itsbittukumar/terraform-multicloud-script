# This file only connects the modules. Values come from terraform.tfvars.

module "network" {
  source                  = "../../modules/network"
  name                    = var.name
  vpc_cidr                = var.vpc_cidr
  subnets                 = var.subnets
  flow_log_retention_days = var.flow_log_retention_days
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
  port              = var.app_port
  vpc_id            = module.network.vpc_id
  subnet_ids        = module.network.subnet_ids["app"]
  security_group_id = module.security.sg_ids["internal_lb"]
  health_check_path = var.health_check_path
}

module "app" {
  source            = "../../modules/compute"
  name              = var.name
  tier              = "app"
  instance_count    = var.app_count
  instance_type     = var.app_instance_type
  subnet_ids        = module.network.subnet_ids["app"]
  security_group_id = module.security.sg_ids["app"]
  target_group_arn  = module.internal_lb.target_group_arn
  port              = var.app_port
  db_host           = module.database.address
  db_port           = var.db_port
  depends_on        = [module.network]
}

module "web" {
  source            = "../../modules/compute"
  name              = var.name
  tier              = "web"
  instance_count    = var.web_count
  instance_type     = var.web_instance_type
  subnet_ids        = module.network.subnet_ids["web"]
  security_group_id = module.security.sg_ids["web"]
  target_group_arn  = module.public_lb.target_group_arn
  port              = var.web_port
  upstream          = "http://${module.internal_lb.dns_name}:${var.app_port}"
  depends_on        = [module.network]
}
