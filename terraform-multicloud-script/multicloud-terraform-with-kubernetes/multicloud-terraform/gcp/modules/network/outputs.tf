output "network_id" {
  value = google_compute_network.this.id
}

output "subnet_ids" {
  value = { for k, v in google_compute_subnetwork.tier : k => v.id }
}
