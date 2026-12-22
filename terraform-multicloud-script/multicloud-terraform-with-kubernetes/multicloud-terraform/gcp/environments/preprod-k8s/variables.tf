variable "name" { type = string }
variable "environment" { type = string }
variable "project_id" { type = string }
variable "region" { type = string }
variable "zone" { type = string }
variable "allowed_cidr" { type = string }
variable "cspm_test" { type = bool }

variable "nodes_subnet_cidr" { type = string }
variable "pods_cidr" { type = string }
variable "services_cidr" { type = string }
variable "master_cidr" { type = string }

variable "node_machine_type" { type = string }
variable "node_count" { type = number }

variable "web_port" { type = number }
variable "app_port" { type = number }
variable "health_check_path" { type = string }

variable "web_image" { type = string }
variable "app_image" { type = string }
variable "use_demo_app" { type = bool }
variable "web_replicas" { type = number }
variable "app_replicas" { type = number }

variable "db_version" { type = string }
variable "db_tier" { type = string }
