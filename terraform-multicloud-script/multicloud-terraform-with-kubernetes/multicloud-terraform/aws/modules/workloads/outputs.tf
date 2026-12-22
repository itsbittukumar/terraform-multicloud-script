output "lb_address" {
  value = coalesce(
    try(kubernetes_service_v1.web.status[0].load_balancer[0].ingress[0].hostname, ""),
    try(kubernetes_service_v1.web.status[0].load_balancer[0].ingress[0].ip, "")
  )
}

output "namespace" {
  value = kubernetes_namespace_v1.this.metadata[0].name
}
