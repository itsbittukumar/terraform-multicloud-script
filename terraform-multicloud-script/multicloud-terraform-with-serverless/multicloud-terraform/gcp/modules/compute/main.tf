resource "google_compute_instance" "this" {
  count        = var.instance_count
  name         = "${var.name}-${var.tier}-${count.index + 1}"
  machine_type = var.machine_type
  zone         = var.zone
  tags         = ["${var.name}-${var.tier}"]

  boot_disk {
    initialize_params {
      image = "ubuntu-os-cloud/ubuntu-2204-lts"
    }
  }
  network_interface {
    subnetwork = var.subnet_id
  }
  metadata_startup_script = replace(templatefile("${path.module}/templates/init.sh.tpl", {
    name     = var.tier
    port     = var.port
    upstream = var.upstream
    db_host  = var.db_host
    db_port  = 5432
  }), "\r", "")
}

resource "google_compute_instance_group" "this" {
  name      = "${var.name}-${var.tier}-ig"
  zone      = var.zone
  instances = google_compute_instance.this[*].self_link
}
