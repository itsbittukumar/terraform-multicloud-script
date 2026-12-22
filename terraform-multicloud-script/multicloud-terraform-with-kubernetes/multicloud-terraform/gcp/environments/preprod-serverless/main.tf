module "network" {
  source          = "../../modules/network"
  name            = var.name
  region          = var.region
  web_subnet_cidr = var.web_subnet_cidr
  app_subnet_cidr = var.app_subnet_cidr
}

module "database" {
  source           = "../../modules/database"
  name             = var.name
  region           = var.region
  zone             = var.zone
  network_id       = module.network.network_id
  database_version = var.db_version
  tier             = var.db_tier
}

module "serverless" {
  source        = "../../modules/serverless"
  name          = var.name
  region        = var.region
  network_id    = module.network.network_id
  subnet_ids    = module.network.subnet_ids
  public_access = var.public_access
  command       = var.use_demo_app ? ["python3", "-c", file("${path.module}/demo.py")] : []
  web_image     = var.web_image
  app_image     = var.app_image
  web_port      = var.web_port
  app_port      = var.app_port
  web_count     = var.web_count
  app_count     = var.app_count
  cpu           = var.cpu
  memory        = var.memory
  db_host       = module.database.private_ip
  depends_on    = [module.network]
}
