output "website_url" {
  value = "http://${azurerm_public_ip.ip["lb"].ip_address}"
}
