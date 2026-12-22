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
}

module "serverless" {
  source              = "../../modules/serverless"
  name                = var.name
  location            = module.network.location
  resource_group_name = module.network.resource_group_name
  tags                = local.tags
  vnet_name           = module.network.vnet_name
  subnet_cidr         = var.containerapps_subnet_cidr
  db_subnet_id        = module.network.subnet_ids["db"]
  log_retention_days  = var.log_retention_days
  allowed_cidr        = var.allowed_cidr
  command             = var.use_demo_app ? ["python3", "-c", file("${path.module}/demo.py")] : []
  web_image           = var.web_image
  app_image           = var.app_image
  web_port            = var.web_port
  app_port            = var.app_port
  web_count           = var.web_count
  app_count           = var.app_count
  cpu                 = var.cpu
  memory              = var.memory
  db_host             = module.database.fqdn
  depends_on          = [module.network]
}
