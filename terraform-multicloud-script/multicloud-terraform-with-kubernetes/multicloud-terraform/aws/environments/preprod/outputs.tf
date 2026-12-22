output "website_url" {
  value = "http://${module.public_lb.dns_name}:${var.web_port}"
}

output "web_private_ips" {
  value = module.web.private_ips
}

output "app_private_ips" {
  value = module.app.private_ips
}
