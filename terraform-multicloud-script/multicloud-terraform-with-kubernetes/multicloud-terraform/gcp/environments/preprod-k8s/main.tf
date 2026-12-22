module "network" {
  source            = "../../modules/k8s-network"
  name              = var.name
  region            = var.region
  nodes_subnet_cidr = var.nodes_subnet_cidr
  pods_cidr         = var.pods_cidr
  services_cidr     = var.services_cidr
}

module "gke" {
  source              = "../../modules/gke"
  name                = var.name
  project_id          = var.project_id
  zone                = var.zone
  network_id          = module.network.network_id
  subnet_id           = module.network.subnet_id
  pods_range_name     = module.network.pods_range_name
  services_range_name = module.network.services_range_name
  master_cidr         = var.master_cidr
  api_allowed_cidr    = var.allowed_cidr
  node_machine_type   = var.node_machine_type
  node_count          = var.node_count
  depends_on          = [module.network]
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

module "workloads" {
  source            = "../../modules/workloads"
  name              = var.name
  namespace         = var.name
  allowed_cidr      = var.allowed_cidr
  web_port          = var.web_port
  app_port          = var.app_port
  web_replicas      = var.web_replicas
  app_replicas      = var.app_replicas
  web_image         = var.web_image
  app_image         = var.app_image
  use_demo_app      = var.use_demo_app
  health_check_path = var.health_check_path
  db_host           = module.database.private_ip
  db_port           = 5432
  depends_on        = [module.gke]
}

# Intentionally insecure, for CSPM testing. Targets a tag that no VM has.
resource "google_compute_firewall" "cspm_test" {
  count         = var.cspm_test ? 1 : 0
  name          = "${var.name}-cspm-test-open"
  network       = module.network.network_id
  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["cspm-test-unused"]
  allow {
    protocol = "tcp"
    ports    = ["22", "3389"]
  }
}
