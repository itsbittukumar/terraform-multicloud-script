output "website_url" {
  value = "http://${module.workloads.lb_address}:${var.web_port}"
}

output "kubectl_setup" {
  value = "gcloud container clusters get-credentials ${module.gke.name} --zone ${var.zone} --project ${var.project_id}"
}
