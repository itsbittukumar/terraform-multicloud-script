output "website_url" {
  value = "http://${module.workloads.lb_address}:${var.web_port}"
}

output "kubectl_setup" {
  value = "aws eks update-kubeconfig --name ${module.eks.name} --region ${var.region}"
}
