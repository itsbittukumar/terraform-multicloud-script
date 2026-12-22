resource "google_compute_instance_group" "ig" {
  for_each  = local.vms
  name      = "${var.name}-${each.key}-ig"
  zone      = data.google_compute_zones.az.names[each.value.zone]
  instances = [google_compute_instance.vm[each.key].self_link]
}

resource "google_compute_region_health_check" "hc" {
  for_each = local.tiers
  name     = "${var.name}-${each.key}-hc"
  region   = var.region
  http_health_check {
    port         = each.value.port
    request_path = "/health"
  }
}

resource "google_compute_region_backend_service" "be" {
  for_each              = local.tiers
  name                  = "${var.name}-${each.key}-backend"
  region                = var.region
  protocol              = "TCP"
  load_balancing_scheme = each.key == "web" ? "EXTERNAL" : "INTERNAL"
  health_checks         = [google_compute_region_health_check.hc[each.key].id]
  dynamic "backend" {
    for_each = [for k, v in local.vms : k if v.tier == each.key]
    content {
      group          = google_compute_instance_group.ig[backend.value].self_link
      balancing_mode = "CONNECTION"
    }
  }
}

resource "google_compute_address" "web" {
  name   = "${var.name}-web-lb-ip"
  region = var.region
}

resource "google_compute_forwarding_rule" "web" {
  name                  = "${var.name}-web-lb"
  region                = var.region
  load_balancing_scheme = "EXTERNAL"
  ip_protocol           = "TCP"
  port_range            = "80"
  ip_address            = google_compute_address.web.address
  backend_service       = google_compute_region_backend_service.be["web"].id
}

resource "google_compute_forwarding_rule" "app" {
  name                  = "${var.name}-app-lb"
  region                = var.region
  load_balancing_scheme = "INTERNAL"
  ip_protocol           = "TCP"
  ports                 = ["8080"]
  ip_address            = local.app_lb_ip
  network               = google_compute_network.vpc.id
  subnetwork            = google_compute_subnetwork.tier["app"].id
  backend_service       = google_compute_region_backend_service.be["app"].id
}
