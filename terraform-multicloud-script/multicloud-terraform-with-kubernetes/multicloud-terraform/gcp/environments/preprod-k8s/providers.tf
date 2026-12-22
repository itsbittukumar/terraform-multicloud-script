provider "google" {
  project = var.project_id
  region  = var.region
  default_labels = {
    environment = var.environment
    managed-by  = "terraform"
  }
}

data "google_client_config" "default" {}

provider "kubernetes" {
  host                   = "https://${module.gke.endpoint}"
  token                  = data.google_client_config.default.access_token
  cluster_ca_certificate = base64decode(module.gke.ca)
}
