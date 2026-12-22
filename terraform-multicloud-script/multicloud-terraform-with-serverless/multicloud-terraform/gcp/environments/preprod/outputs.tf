output "website_url" {
  value = "http://${module.public_lb.ip_address}:${var.web_port}"
}
