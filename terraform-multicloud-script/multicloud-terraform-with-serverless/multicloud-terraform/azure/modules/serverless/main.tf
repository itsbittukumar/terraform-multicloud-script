resource "azurerm_subnet" "this" {
  name                 = "containerapps-subnet"
  resource_group_name  = var.resource_group_name
  virtual_network_name = var.vnet_name
  address_prefixes     = [var.subnet_cidr]
  delegation {
    name = "containerapps"
    service_delegation {
      name    = "Microsoft.App/environments"
      actions = ["Microsoft.Network/virtualNetworks/subnets/join/action"]
    }
  }
}

resource "azurerm_network_security_group" "db" {
  name                = "${var.name}-db-nsg"
  location            = var.location
  resource_group_name = var.resource_group_name
  tags                = var.tags
  security_rule {
    name                       = "allow-postgres-from-containerapps"
    priority                   = 100
    direction                  = "Inbound"
    access                     = "Allow"
    protocol                   = "Tcp"
    source_port_range          = "*"
    destination_port_range     = "5432"
    source_address_prefix      = var.subnet_cidr
    destination_address_prefix = "*"
  }
}

resource "azurerm_subnet_network_security_group_association" "db" {
  subnet_id                 = var.db_subnet_id
  network_security_group_id = azurerm_network_security_group.db.id
}

resource "azurerm_log_analytics_workspace" "this" {
  name                = "${var.name}-logs"
  location            = var.location
  resource_group_name = var.resource_group_name
  sku                 = "PerGB2018"
  retention_in_days   = var.log_retention_days
  tags                = var.tags
}

resource "azurerm_container_app_environment" "this" {
  name                       = "${var.name}-env"
  location                   = var.location
  resource_group_name        = var.resource_group_name
  log_analytics_workspace_id = azurerm_log_analytics_workspace.this.id
  infrastructure_subnet_id   = azurerm_subnet.this.id
  tags                       = var.tags
  workload_profile {
    name                  = "Consumption"
    workload_profile_type = "Consumption"
  }
}

resource "azurerm_container_app" "app" {
  name                         = "${var.name}-app"
  resource_group_name          = var.resource_group_name
  container_app_environment_id = azurerm_container_app_environment.this.id
  revision_mode                = "Single"
  workload_profile_name        = "Consumption"
  tags                         = var.tags
  template {
    min_replicas = var.app_count
    max_replicas = var.app_count
    container {
      name    = "app"
      image   = var.app_image
      cpu     = var.cpu
      memory  = var.memory
      command = var.command
      env {
        name  = "TIER_NAME"
        value = "app"
      }
      env {
        name  = "TIER_PORT"
        value = tostring(var.app_port)
      }
      env {
        name  = "DB_HOST"
        value = var.db_host
      }
    }
  }
  ingress {
    external_enabled           = false
    allow_insecure_connections = true
    target_port                = var.app_port
    traffic_weight {
      latest_revision = true
      percentage      = 100
    }
  }
}

resource "azurerm_container_app" "web" {
  name                         = "${var.name}-web"
  resource_group_name          = var.resource_group_name
  container_app_environment_id = azurerm_container_app_environment.this.id
  revision_mode                = "Single"
  workload_profile_name        = "Consumption"
  tags                         = var.tags
  template {
    min_replicas = var.web_count
    max_replicas = var.web_count
    container {
      name    = "web"
      image   = var.web_image
      cpu     = var.cpu
      memory  = var.memory
      command = var.command
      env {
        name  = "TIER_NAME"
        value = "web"
      }
      env {
        name  = "TIER_PORT"
        value = tostring(var.web_port)
      }
      env {
        name  = "UPSTREAM"
        value = "http://${azurerm_container_app.app.name}"
      }
    }
  }
  ingress {
    external_enabled = true
    target_port      = var.web_port
    traffic_weight {
      latest_revision = true
      percentage      = 100
    }
    dynamic "ip_security_restriction" {
      for_each = var.allowed_cidr == "0.0.0.0/0" ? [] : [var.allowed_cidr]
      content {
        name             = "allowed"
        action           = "Allow"
        ip_address_range = ip_security_restriction.value
      }
    }
  }
}
