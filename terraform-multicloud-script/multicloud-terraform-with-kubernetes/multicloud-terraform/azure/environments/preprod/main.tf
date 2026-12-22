locals {
  tags = { Project = var.name, Environment = var.environment, ManagedBy = "terraform" }
}

module "network" {
  source          = "../../modules/network"
  name            = var.name
  location        = var.location
  tags            = local.tags
  vnet_cidr       = var.vnet_cidr
  web_subnet_cidr = var.web_subnet_cidr
  app_subnet_cidr = var.app_subnet_cidr
  db_subnet_cidr  = var.db_subnet_cidr
}

module "security" {
  source              = "../../modules/security"
  name                = var.name
  location            = module.network.location
  resource_group_name = module.network.resource_group_name
  tags                = local.tags
  subnet_ids          = module.network.subnet_ids
  allowed_cidr        = var.allowed_cidr
  web_subnet_cidr     = var.web_subnet_cidr
  app_subnet_cidr     = var.app_subnet_cidr
  web_port            = var.web_port
  app_port            = var.app_port
  cspm_test           = var.cspm_test
}

module "database" {
  source                = "../../modules/database"
  name                  = var.name
  location              = module.network.location
  resource_group_name   = module.network.resource_group_name
  tags                  = local.tags
  vnet_id               = module.network.vnet_id
  subnet_id             = module.network.subnet_ids["db"]
  engine_version        = var.db_engine_version
  sku_name              = var.db_sku_name
  storage_mb            = var.db_storage_mb
  backup_retention_days = var.db_backup_retention_days
  depends_on            = [module.security]
}

module "public_lb" {
  source              = "../../modules/loadbalancer"
  name                = "${var.name}-web"
  location            = module.network.location
  resource_group_name = module.network.resource_group_name
  tags                = local.tags
  internal            = false
  port                = var.web_port
  health_check_path   = var.health_check_path
}

module "internal_lb" {
  source              = "../../modules/loadbalancer"
  name                = "${var.name}-app"
  location            = module.network.location
  resource_group_name = module.network.resource_group_name
  tags                = local.tags
  internal            = true
  port                = var.app_port
  health_check_path   = var.health_check_path
  subnet_id           = module.network.subnet_ids["app"]
  private_ip          = cidrhost(var.app_subnet_cidr, 100)
}

module "app" {
  source              = "../../modules/compute"
  name                = var.name
  tier                = "app"
  location            = module.network.location
  resource_group_name = module.network.resource_group_name
  tags                = local.tags
  instance_count      = var.app_count
  vm_size             = var.app_vm_size
  subnet_id           = module.network.subnet_ids["app"]
  backend_pool_id     = module.internal_lb.backend_pool_id
  port                = var.app_port
  db_host             = module.database.fqdn
  depends_on          = [module.network, module.security, module.internal_lb]
}

module "web" {
  source              = "../../modules/compute"
  name                = var.name
  tier                = "web"
  location            = module.network.location
  resource_group_name = module.network.resource_group_name
  tags                = local.tags
  instance_count      = var.web_count
  vm_size             = var.web_vm_size
  subnet_id           = module.network.subnet_ids["web"]
  backend_pool_id     = module.public_lb.backend_pool_id
  port                = var.web_port
  upstream            = "http://${module.internal_lb.ip_address}:${var.app_port}"
  depends_on          = [module.network, module.security]
}
