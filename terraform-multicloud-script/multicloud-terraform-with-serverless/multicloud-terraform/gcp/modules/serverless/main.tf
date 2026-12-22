resource "google_cloud_run_v2_service" "app" {
  name                = "${var.name}-app"
  location            = var.region
  ingress             = "INGRESS_TRAFFIC_INTERNAL_ONLY"
  deletion_protection = false
  template {
    scaling {
      min_instance_count = var.app_count
      max_instance_count = var.app_count
    }
    vpc_access {
      egress = "PRIVATE_RANGES_ONLY"
      network_interfaces {
        network    = var.network_id
        subnetwork = var.subnet_ids["app"]
      }
    }
    containers {
      image   = var.app_image
      command = var.command
      ports {
        container_port = var.app_port
      }
      resources {
        limits = {
          cpu    = var.cpu
          memory = var.memory
        }
      }
      env {
        name  = "TIER_NAME"
        value = "app"
      }
      env {
        name  = "TIER_PORT"
        value = tostring(var.app_port)
      }
      env {
        name  = "DB_HOST"
        value = var.db_host
      }
    }
  }
}

# App has internal-only ingress; web calls it through the VPC.
resource "google_cloud_run_v2_service_iam_member" "app" {
  name     = google_cloud_run_v2_service.app.name
  location = var.region
  role     = "roles/run.invoker"
  member   = "allUsers"
}

resource "google_cloud_run_v2_service" "web" {
  name                = "${var.name}-web"
  location            = var.region
  ingress             = "INGRESS_TRAFFIC_ALL"
  deletion_protection = false
  template {
    scaling {
      min_instance_count = var.web_count
      max_instance_count = var.web_count
    }
    vpc_access {
      egress = "ALL_TRAFFIC"
      network_interfaces {
        network    = var.network_id
        subnetwork = var.subnet_ids["web"]
      }
    }
    containers {
      image   = var.web_image
      command = var.command
      ports {
        container_port = var.web_port
      }
      resources {
        limits = {
          cpu    = var.cpu
          memory = var.memory
        }
      }
      env {
        name  = "TIER_NAME"
        value = "web"
      }
      env {
        name  = "TIER_PORT"
        value = tostring(var.web_port)
      }
      env {
        name  = "UPSTREAM"
        value = google_cloud_run_v2_service.app.uri
      }
    }
  }
}

resource "google_cloud_run_v2_service_iam_member" "web" {
  count    = var.public_access ? 1 : 0
  name     = google_cloud_run_v2_service.web.name
  location = var.region
  role     = "roles/run.invoker"
  member   = "allUsers"
}
