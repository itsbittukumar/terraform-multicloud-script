resource "google_compute_instance" "vm" {
  for_each     = local.vms
  name         = "${var.name}-${each.key}"
  machine_type = "e2-small"
  zone         = data.google_compute_zones.az.names[each.value.zone]
  tags         = ["${var.name}-${each.value.tier}"]

  boot_disk {
    initialize_params {
      image = "ubuntu-os-cloud/ubuntu-2204-lts"
    }
  }
  network_interface {
    subnetwork = google_compute_subnetwork.tier[each.value.tier].id
    network_ip = each.value.ip
  }
  metadata_startup_script = replace(templatefile("${path.module}/../scripts/init.sh.tpl", {
    name     = each.value.tier
    port     = local.tiers[each.value.tier].port
    upstream = each.value.tier == "web" ? "http://${local.app_lb_ip}:8080" : ""
    db_host  = each.value.tier == "app" ? google_sql_database_instance.db.private_ip_address : ""
  }), "\r", "")
  depends_on = [google_compute_router_nat.nat]
}
