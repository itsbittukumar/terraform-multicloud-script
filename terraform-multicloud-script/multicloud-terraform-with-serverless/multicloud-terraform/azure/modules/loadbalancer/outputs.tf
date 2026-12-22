output "backend_pool_id" {
  value = azurerm_lb_backend_address_pool.this.id
}

output "ip_address" {
  value = var.internal ? var.private_ip : azurerm_public_ip.this[0].ip_address
}
