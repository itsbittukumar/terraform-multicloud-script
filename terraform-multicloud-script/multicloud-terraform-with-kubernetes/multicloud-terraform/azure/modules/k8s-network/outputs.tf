output "resource_group_name" {
  value = azurerm_resource_group.this.name
}

output "location" {
  value = azurerm_resource_group.this.location
}

output "vnet_id" {
  value = azurerm_virtual_network.this.id
}

output "nodes_subnet_id" {
  value = azurerm_subnet.nodes.id
}

output "db_subnet_id" {
  value      = azurerm_subnet.db.id
  depends_on = [azurerm_subnet_network_security_group_association.db]
}
