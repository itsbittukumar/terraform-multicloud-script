resource "azurerm_network_interface" "vm" {
  for_each            = local.vms
  name                = "${var.name}-${each.key}-nic"
  location            = azurerm_resource_group.rg.location
  resource_group_name = azurerm_resource_group.rg.name
  tags                = local.tags
  ip_configuration {
    name                          = "internal"
    subnet_id                     = azurerm_subnet.tier[each.value.tier].id
    private_ip_address_allocation = "Static"
    private_ip_address            = each.value.ip
  }
}

resource "tls_private_key" "vm" {
  algorithm = "RSA"
  rsa_bits  = 4096
}

resource "azurerm_linux_virtual_machine" "vm" {
  for_each                        = local.vms
  name                            = "${var.name}-${each.key}"
  location                        = azurerm_resource_group.rg.location
  resource_group_name             = azurerm_resource_group.rg.name
  size                            = var.vm_size
  zone                            = each.value.zone
  admin_username                  = "azureuser"
  disable_password_authentication = true
  network_interface_ids           = [azurerm_network_interface.vm[each.key].id]
  tags                            = merge(local.tags, { Tier = each.value.tier })
  custom_data = base64encode(replace(templatefile("${path.module}/../scripts/init.sh.tpl", {
    name     = each.value.tier
    port     = local.tiers[each.value.tier].port
    upstream = each.value.tier == "web" ? "http://${local.app_lb_ip}:8080" : ""
    db_host  = each.value.tier == "app" ? azurerm_postgresql_flexible_server.db.fqdn : ""
  }), "\r", ""))

  admin_ssh_key {
    username   = "azureuser"
    public_key = tls_private_key.vm.public_key_openssh
  }
  os_disk {
    caching              = "ReadWrite"
    storage_account_type = "Standard_LRS"
  }
  source_image_reference {
    publisher = "Canonical"
    offer     = "0001-com-ubuntu-server-jammy"
    sku       = "22_04-lts-gen2"
    version   = "latest"
  }
  depends_on = [
    azurerm_subnet_network_security_group_association.tier,
    azurerm_subnet_nat_gateway_association.nat,
  ]
}
