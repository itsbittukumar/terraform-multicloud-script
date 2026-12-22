locals {
  tags = { Project = var.name, Environment = var.environment, ManagedBy = "terraform" }
}

module "network" {
  source            = "../../modules/k8s-network"
  name              = var.name
  location          = var.location
  tags              = local.tags
  vnet_cidr         = var.vnet_cidr
  nodes_subnet_cidr = var.nodes_subnet_cidr
  db_subnet_cidr    = var.db_subnet_cidr
}

module "aks" {
  source              = "../../modules/aks"
  name                = var.name
  location            = module.network.location
  resource_group_name = module.network.resource_group_name
  tags                = local.tags
  subnet_id           = module.network.nodes_subnet_id
  api_allowed_cidr    = var.allowed_cidr
  kubernetes_version  = var.kubernetes_version
  node_vm_size        = var.node_vm_size
  node_count          = var.node_count
  service_cidr        = var.service_cidr
  dns_service_ip      = var.dns_service_ip
  pod_cidr            = var.pod_cidr
}

module "database" {
  source                = "../../modules/database"
  name                  = var.name
  location              = module.network.location
  resource_group_name   = module.network.resource_group_name
  tags                  = local.tags
  vnet_id               = module.network.vnet_id
  subnet_id             = module.network.db_subnet_id
  engine_version        = var.db_engine_version
  sku_name              = var.db_sku_name
  storage_mb            = var.db_storage_mb
  backup_retention_days = var.db_backup_retention_days
}

module "workloads" {
  source            = "../../modules/workloads"
  name              = var.name
  namespace         = var.name
  allowed_cidr      = var.allowed_cidr
  web_port          = var.web_port
  app_port          = var.app_port
  web_replicas      = var.web_replicas
  app_replicas      = var.app_replicas
  web_image         = var.web_image
  app_image         = var.app_image
  use_demo_app      = var.use_demo_app
  health_check_path = var.health_check_path
  db_host           = module.database.fqdn
  db_port           = 5432
  web_service_annotations = {
    "service.beta.kubernetes.io/azure-load-balancer-health-probe-request-path" = var.health_check_path
  }
  depends_on = [module.aks]
}

# Intentionally insecure, for CSPM testing. Not attached to any resource.
resource "azurerm_network_security_group" "cspm_test" {
  count               = var.cspm_test ? 1 : 0
  name                = "${var.name}-cspm-test-nsg"
  location            = module.network.location
  resource_group_name = module.network.resource_group_name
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
