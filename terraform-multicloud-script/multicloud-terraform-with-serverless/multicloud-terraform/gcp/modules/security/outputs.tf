output "firewall_ids" {
  value = { for k, v in google_compute_firewall.tier : k => v.id }
}
