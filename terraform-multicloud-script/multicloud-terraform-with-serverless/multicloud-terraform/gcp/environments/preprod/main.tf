module "network" {
  source          = "../../modules/network"
  name            = var.name
  region          = var.region
  web_subnet_cidr = var.web_subnet_cidr
  app_subnet_cidr = var.app_subnet_cidr
}

module "security" {
  source          = "../../modules/security"
  name            = var.name
  network_id      = module.network.network_id
  allowed_cidr    = var.allowed_cidr
  web_subnet_cidr = var.web_subnet_cidr
  web_port        = var.web_port
  app_port        = var.app_port
  cspm_test       = var.cspm_test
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

module "app" {
  source         = "../../modules/compute"
  name           = var.name
  tier           = "app"
  zone           = var.zone
  instance_count = var.app_count
  machine_type   = var.app_machine_type
  subnet_id      = module.network.subnet_ids["app"]
  port           = var.app_port
  db_host        = module.database.private_ip
  depends_on     = [module.network, module.security]
}

module "internal_lb" {
  source            = "../../modules/loadbalancer"
  name              = "${var.name}-app"
  region            = var.region
  internal          = true
  port              = var.app_port
  health_check_path = var.health_check_path
  instance_group    = module.app.instance_group
  network_id        = module.network.network_id
  subnet_id         = module.network.subnet_ids["app"]
  private_ip        = cidrhost(var.app_subnet_cidr, 100)
}

module "web" {
  source         = "../../modules/compute"
  name           = var.name
  tier           = "web"
  zone           = var.zone
  instance_count = var.web_count
  machine_type   = var.web_machine_type
  subnet_id      = module.network.subnet_ids["web"]
  port           = var.web_port
  upstream       = "http://${cidrhost(var.app_subnet_cidr, 100)}:${var.app_port}"
  depends_on     = [module.network, module.security]
}

module "public_lb" {
  source            = "../../modules/loadbalancer"
  name              = "${var.name}-web"
  region            = var.region
  internal          = false
  port              = var.web_port
  health_check_path = var.health_check_path
  instance_group    = module.web.instance_group
}
