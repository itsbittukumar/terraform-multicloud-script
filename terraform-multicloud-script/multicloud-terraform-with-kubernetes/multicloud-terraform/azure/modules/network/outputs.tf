output "resource_group_name" {
  value = azurerm_resource_group.this.name
}

output "location" {
  value = azurerm_resource_group.this.location
}

output "vnet_id" {
  value = azurerm_virtual_network.this.id
}

output "subnet_ids" {
  value = {
    web = azurerm_subnet.tier["web"].id
    app = azurerm_subnet.tier["app"].id
    db  = azurerm_subnet.db.id
  }
}

output "vnet_name" {
  value = azurerm_virtual_network.this.name
}
