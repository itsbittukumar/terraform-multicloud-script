locals {
  tiers = {
    web = { port = var.web_port, sources = [var.allowed_cidr] }
    app = { port = var.app_port, sources = [var.web_subnet_cidr] }
  }
}

resource "google_compute_firewall" "tier" {
  for_each      = local.tiers
  name          = "${var.name}-allow-${each.key}"
  network       = var.network_id
  source_ranges = each.value.sources
  target_tags   = ["${var.name}-${each.key}"]
  allow {
    protocol = "tcp"
    ports    = [tostring(each.value.port)]
  }
}

resource "google_compute_firewall" "health" {
  for_each      = local.tiers
  name          = "${var.name}-allow-${each.key}-health"
  network       = var.network_id
  source_ranges = ["35.191.0.0/16", "130.211.0.0/22", "209.85.152.0/22", "209.85.204.0/22"]
  target_tags   = ["${var.name}-${each.key}"]
  allow {
    protocol = "tcp"
    ports    = [tostring(each.value.port)]
  }
}

# Intentionally insecure, for CSPM testing. Targets a tag that no VM has.
resource "google_compute_firewall" "cspm_test" {
  count         = var.cspm_test ? 1 : 0
  name          = "${var.name}-cspm-test-open"
  network       = var.network_id
  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["cspm-test-unused"]
  allow {
    protocol = "tcp"
    ports    = ["22", "3389"]
  }
}
