output "ip_address" {
  value = var.internal ? var.private_ip : google_compute_address.this[0].address
}
