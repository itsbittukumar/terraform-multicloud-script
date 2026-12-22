variable "name" { type = string }
variable "environment" { type = string }
variable "project_id" { type = string }
variable "region" { type = string }
variable "zone" { type = string }
variable "allowed_cidr" { type = string }
variable "cspm_test" { type = bool }

variable "web_subnet_cidr" { type = string }
variable "app_subnet_cidr" { type = string }

variable "web_port" { type = number }
variable "app_port" { type = number }
variable "health_check_path" { type = string }

variable "web_count" { type = number }
variable "web_machine_type" { type = string }
variable "app_count" { type = number }
variable "app_machine_type" { type = string }

variable "db_version" { type = string }
variable "db_tier" { type = string }
