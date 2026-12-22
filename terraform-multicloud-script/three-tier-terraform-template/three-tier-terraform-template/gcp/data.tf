data "google_compute_zones" "az" {
  region = var.region
  status = "UP"
}
