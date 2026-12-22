resource "azurerm_lb" "lb" {
  for_each            = local.tiers
  name                = "${var.name}-${each.key}-lb"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  sku                 = "Standard"
  tags                = local.tags
  frontend_ip_configuration {
    name                          = "frontend"
    public_ip_address_id          = each.key == "web" ? azurerm_public_ip.ip["lb"].id : null
    subnet_id                     = each.key == "app" ? azurerm_subnet.tier["app"].id : null
    private_ip_address_allocation = each.key == "app" ? "Static" : "Dynamic"
    private_ip_address            = each.key == "app" ? local.app_lb_ip : null
  }
}

resource "azurerm_lb_backend_address_pool" "pool" {
  for_each        = local.tiers
  name            = "${each.key}-pool"
  loadbalancer_id = azurerm_lb.lb[each.key].id
}

resource "azurerm_lb_probe" "probe" {
  for_each        = local.tiers
  name            = "${each.key}-probe"
  loadbalancer_id = azurerm_lb.lb[each.key].id
  protocol        = "Http"
  port            = each.value.port
  request_path    = "/health"
}

resource "azurerm_lb_rule" "rule" {
  for_each                       = local.tiers
  name                           = "${each.key}-rule"
  loadbalancer_id                = azurerm_lb.lb[each.key].id
  protocol                       = "Tcp"
  frontend_port                  = each.value.port
  backend_port                   = each.value.port
  frontend_ip_configuration_name = "frontend"
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.pool[each.key].id]
  probe_id                       = azurerm_lb_probe.probe[each.key].id
  disable_outbound_snat          = true
}

resource "azurerm_network_interface_backend_address_pool_association" "vm" {
  for_each                = local.vms
  network_interface_id    = azurerm_network_interface.vm[each.key].id
  ip_configuration_name   = "internal"
  backend_address_pool_id = azurerm_lb_backend_address_pool.pool[each.value.tier].id
}
