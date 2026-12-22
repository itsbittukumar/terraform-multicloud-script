output "website_url" {
  value = "http://${google_compute_address.web.address}"
}
