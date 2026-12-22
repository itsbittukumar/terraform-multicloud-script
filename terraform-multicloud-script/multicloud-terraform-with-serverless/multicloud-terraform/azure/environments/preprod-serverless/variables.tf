variable "name" { type = string }
variable "environment" { type = string }
variable "subscription_id" { type = string }
variable "location" { type = string }
variable "allowed_cidr" { type = string }

variable "vnet_cidr" { type = string }
variable "web_subnet_cidr" { type = string }
variable "app_subnet_cidr" { type = string }
variable "db_subnet_cidr" { type = string }
variable "containerapps_subnet_cidr" { type = string }
variable "log_retention_days" { type = number }

variable "web_port" { type = number }
variable "app_port" { type = number }

variable "web_image" { type = string }
variable "app_image" { type = string }
variable "use_demo_app" { type = bool }
variable "web_count" { type = number }
variable "app_count" { type = number }
variable "cpu" { type = number }
variable "memory" { type = string }

variable "db_engine_version" { type = string }
variable "db_sku_name" { type = string }
variable "db_storage_mb" { type = number }
variable "db_backup_retention_days" { type = number }
