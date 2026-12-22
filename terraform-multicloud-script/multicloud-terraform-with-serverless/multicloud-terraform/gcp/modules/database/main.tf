resource "random_id" "suffix" {
  byte_length = 3
}

resource "google_compute_global_address" "this" {
  name          = "${var.name}-sql-range"
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  prefix_length = 16
  network       = var.network_id
}

resource "google_service_networking_connection" "this" {
  network                 = var.network_id
  service                 = "servicenetworking.googleapis.com"
  reserved_peering_ranges = [google_compute_global_address.this.name]
  deletion_policy         = "ABANDON"
}

resource "google_compute_firewall" "deny_web_to_db" {
  name               = "${var.name}-deny-web-to-db"
  network            = var.network_id
  direction          = "EGRESS"
  priority           = 900
  destination_ranges = ["${google_compute_global_address.this.address}/16"]
  target_tags        = ["${var.name}-web"]
  deny {
    protocol = "tcp"
    ports    = ["5432"]
  }
}

resource "google_sql_database_instance" "this" {
  name                = "${var.name}-pg-${random_id.suffix.hex}"
  database_version    = var.database_version
  region              = var.region
  deletion_protection = false
  settings {
    tier              = var.tier
    edition           = "ENTERPRISE"
    availability_type = "ZONAL"
    location_preference {
      zone = var.zone
    }
    ip_configuration {
      ipv4_enabled    = false
      private_network = var.network_id
    }
    backup_configuration {
      enabled = true
    }
  }
  depends_on = [google_service_networking_connection.this]
}

resource "google_sql_database" "this" {
  name     = "appdb"
  instance = google_sql_database_instance.this.name
}
