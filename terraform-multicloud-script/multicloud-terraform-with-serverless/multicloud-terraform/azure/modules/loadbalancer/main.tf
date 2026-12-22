resource "azurerm_public_ip" "this" {
  count               = var.internal ? 0 : 1
  name                = "${var.name}-lb-pip"
  location            = var.location
  resource_group_name = var.resource_group_name
  allocation_method   = "Static"
  sku                 = "Standard"
  tags                = var.tags
}

resource "azurerm_lb" "this" {
  name                = "${var.name}-lb"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "Standard"
  tags                = var.tags
  frontend_ip_configuration {
    name                          = "frontend"
    public_ip_address_id          = var.internal ? null : azurerm_public_ip.this[0].id
    subnet_id                     = var.internal ? var.subnet_id : null
    private_ip_address_allocation = var.internal ? "Static" : "Dynamic"
    private_ip_address            = var.internal ? var.private_ip : null
  }
}

resource "azurerm_lb_backend_address_pool" "this" {
  name            = "${var.name}-pool"
  loadbalancer_id = azurerm_lb.this.id
}

resource "azurerm_lb_probe" "this" {
  name            = "${var.name}-probe"
  loadbalancer_id = azurerm_lb.this.id
  protocol        = "Http"
  port            = var.port
  request_path    = var.health_check_path
}

resource "azurerm_lb_rule" "this" {
  name                           = "${var.name}-rule"
  loadbalancer_id                = azurerm_lb.this.id
  protocol                       = "Tcp"
  frontend_port                  = var.port
  backend_port                   = var.port
  frontend_ip_configuration_name = "frontend"
  backend_address_pool_ids       = [azurerm_lb_backend_address_pool.this.id]
  probe_id                       = azurerm_lb_probe.this.id
  disable_outbound_snat          = true
}
