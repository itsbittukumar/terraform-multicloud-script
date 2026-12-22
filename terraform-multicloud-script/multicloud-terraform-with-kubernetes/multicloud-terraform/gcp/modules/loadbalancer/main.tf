resource "google_compute_region_health_check" "this" {
  name   = "${var.name}-hc"
  region = var.region
  http_health_check {
    port         = var.port
    request_path = var.health_check_path
  }
}

resource "google_compute_region_backend_service" "this" {
  name                  = "${var.name}-backend"
  region                = var.region
  protocol              = "TCP"
  load_balancing_scheme = var.internal ? "INTERNAL" : "EXTERNAL"
  health_checks         = [google_compute_region_health_check.this.id]
  backend {
    group          = var.instance_group
    balancing_mode = "CONNECTION"
  }
}

resource "google_compute_address" "this" {
  count  = var.internal ? 0 : 1
  name   = "${var.name}-lb-ip"
  region = var.region
}

resource "google_compute_forwarding_rule" "this" {
  name                  = "${var.name}-lb"
  region                = var.region
  load_balancing_scheme = var.internal ? "INTERNAL" : "EXTERNAL"
  ip_protocol           = "TCP"
  port_range            = var.internal ? null : tostring(var.port)
  ports                 = var.internal ? [tostring(var.port)] : null
  ip_address            = var.internal ? var.private_ip : google_compute_address.this[0].address
  network               = var.internal ? var.network_id : null
  subnetwork            = var.internal ? var.subnet_id : null
  backend_service       = google_compute_region_backend_service.this.id
}
