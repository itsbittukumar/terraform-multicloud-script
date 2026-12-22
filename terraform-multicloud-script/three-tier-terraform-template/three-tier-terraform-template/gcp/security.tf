resource "google_compute_firewall" "tier" {
  for_each      = local.tiers
  name          = "${var.name}-allow-${each.key}"
  network       = google_compute_network.vpc.id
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
  network       = google_compute_network.vpc.id
  source_ranges = ["35.191.0.0/16", "130.211.0.0/22", "209.85.152.0/22", "209.85.204.0/22"]
  target_tags   = ["${var.name}-${each.key}"]
  allow {
    protocol = "tcp"
    ports    = [tostring(each.value.port)]
  }
}

resource "google_compute_firewall" "deny_web_to_db" {
  name               = "${var.name}-deny-web-to-db"
  network            = google_compute_network.vpc.id
  direction          = "EGRESS"
  priority           = 900
  destination_ranges = ["${google_compute_global_address.sql.address}/16"]
  target_tags        = ["${var.name}-web"]
  deny {
    protocol = "tcp"
    ports    = ["5432"]
  }
}
