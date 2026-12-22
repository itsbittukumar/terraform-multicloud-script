resource "azurerm_network_security_group" "cspm_test" {
  count               = var.cspm_test ? 1 : 0
  name                = "${var.name}-cspm-test-nsg"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  tags                = local.tags

  dynamic "security_rule" {
    for_each = { ssh = { port = "22", priority = 100 }, rdp = { port = "3389", priority = 110 } }
    content {
      name                       = "open-${security_rule.key}"
      priority                   = security_rule.value.priority
      direction                  = "Inbound"
      access                     = "Allow"
      protocol                   = "Tcp"
      source_port_range          = "*"
      destination_port_range     = security_rule.value.port
      source_address_prefix      = "*"
      destination_address_prefix = "*"
    }
  }
}
