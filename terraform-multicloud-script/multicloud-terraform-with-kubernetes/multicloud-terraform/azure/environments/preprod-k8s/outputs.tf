output "website_url" {
  value = "http://${module.workloads.lb_address}:${var.web_port}"
}

output "kubectl_setup" {
  value = "az aks get-credentials --resource-group ${var.name}-rg --name ${module.aks.name}"
}
