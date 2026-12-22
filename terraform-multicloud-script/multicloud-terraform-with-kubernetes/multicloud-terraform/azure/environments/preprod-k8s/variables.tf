variable "name" { type = string }
variable "environment" { type = string }
variable "subscription_id" { type = string }
variable "location" { type = string }
variable "allowed_cidr" { type = string }
variable "cspm_test" { type = bool }

variable "vnet_cidr" { type = string }
variable "nodes_subnet_cidr" { type = string }
variable "db_subnet_cidr" { type = string }
variable "service_cidr" { type = string }
variable "dns_service_ip" { type = string }
variable "pod_cidr" { type = string }

variable "kubernetes_version" { type = string }
variable "node_vm_size" { type = string }
variable "node_count" { type = number }

variable "web_port" { type = number }
variable "app_port" { type = number }
variable "health_check_path" { type = string }

variable "web_image" { type = string }
variable "app_image" { type = string }
variable "use_demo_app" { type = bool }
variable "web_replicas" { type = number }
variable "app_replicas" { type = number }

variable "db_engine_version" { type = string }
variable "db_sku_name" { type = string }
variable "db_storage_mb" { type = number }
variable "db_backup_retention_days" { type = number }
