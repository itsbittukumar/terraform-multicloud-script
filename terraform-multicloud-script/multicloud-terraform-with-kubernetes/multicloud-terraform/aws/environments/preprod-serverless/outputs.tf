output "website_url" {
  value = "http://${module.public_lb.dns_name}:${var.web_port}"
}

output "ecs_cluster" {
  value = module.serverless.cluster_name
}
