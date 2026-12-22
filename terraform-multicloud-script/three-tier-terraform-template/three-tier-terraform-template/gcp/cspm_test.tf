resource "google_compute_firewall" "cspm_test" {
  count         = var.cspm_test ? 1 : 0
  name          = "${var.name}-cspm-test-open"
  description   = "Intentionally insecure, for CSPM testing"
  network       = google_compute_network.vpc.id
  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["cspm-test-unused"]
  allow {
    protocol = "tcp"
    ports    = ["22", "3389"]
  }
}
