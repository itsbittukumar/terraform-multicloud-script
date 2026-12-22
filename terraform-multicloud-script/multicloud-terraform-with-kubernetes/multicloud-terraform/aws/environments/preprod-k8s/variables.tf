variable "name" {
  type = string
  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{0,14}[a-z0-9]$", var.name))
    error_message = "name: 2-16 characters, lowercase letters, numbers, hyphens."
  }
}

variable "environment" { type = string }
variable "region" { type = string }
variable "allowed_cidr" { type = string }
variable "cspm_test" { type = bool }

variable "vpc_cidr" { type = string }
variable "subnets" {
  type = map(object({
    tier = string
    cidr = string
    az   = number
  }))
}
variable "log_retention_days" { type = number }

variable "kubernetes_version" { type = string }
variable "node_instance_type" { type = string }
variable "node_count" { type = number }
variable "node_max_count" { type = number }

variable "web_port" { type = number }
variable "app_port" { type = number }
variable "db_port" { type = number }
variable "health_check_path" { type = string }

variable "web_image" { type = string }
variable "app_image" { type = string }
variable "use_demo_app" { type = bool }
variable "web_replicas" { type = number }
variable "app_replicas" { type = number }

variable "db_engine_version" { type = string }
variable "db_instance_class" { type = string }
variable "db_storage_gb" { type = number }
variable "db_backup_retention_days" { type = number }
