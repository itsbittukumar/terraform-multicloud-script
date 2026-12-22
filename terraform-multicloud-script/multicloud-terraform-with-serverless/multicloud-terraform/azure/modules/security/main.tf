locals {
  tiers = {
    web = { port = var.web_port, source = var.allowed_cidr == "0.0.0.0/0" ? "*" : var.allowed_cidr }
    app = { port = var.app_port, source = var.web_subnet_cidr }
  }
}

resource "azurerm_network_security_group" "tier" {
  for_each            = local.tiers
  name                = "${var.name}-${each.key}-nsg"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

  security_rule {
    name                       = "allow-tier-port"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = tostring(each.value.port)
    source_address_prefix      = each.value.source
    destination_address_prefix = "*"
  }
  security_rule {
    name                       = "allow-lb-probe"
    priority                   = 3900
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = tostring(each.value.port)
    source_address_prefix      = "AzureLoadBalancer"
    destination_address_prefix = "*"
  }
  security_rule {
    name                       = "deny-other-vnet"
    priority                   = 4000
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "*"
    source_port_range          = "*"
    destination_port_range     = "*"
    source_address_prefix      = "VirtualNetwork"
    destination_address_prefix = "*"
  }
}

resource "azurerm_subnet_network_security_group_association" "tier" {
  for_each                  = local.tiers
  subnet_id                 = var.subnet_ids[each.key]
  network_security_group_id = azurerm_network_security_group.tier[each.key].id
}

resource "azurerm_network_security_group" "db" {
  name                = "${var.name}-db-nsg"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

  security_rule {
    name                       = "allow-postgres-from-app"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "5432"
    source_address_prefix      = var.app_subnet_cidr
    destination_address_prefix = "*"
  }
  security_rule {
    name                       = "deny-postgres-from-web"
    priority                   = 200
    direction                  = "Inbound"
    access                     = "Deny"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "5432"
    source_address_prefix      = var.web_subnet_cidr
    destination_address_prefix = "*"
  }
}

resource "azurerm_subnet_network_security_group_association" "db" {
  subnet_id                 = var.subnet_ids["db"]
  network_security_group_id = azurerm_network_security_group.db.id
}

# Intentionally insecure, for CSPM testing. Not attached to any resource.
resource "azurerm_network_security_group" "cspm_test" {
  count               = var.cspm_test ? 1 : 0
  name                = "${var.name}-cspm-test-nsg"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags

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
