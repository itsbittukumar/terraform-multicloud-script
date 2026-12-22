variable "name" { type = string }
variable "environment" { type = string }
variable "project_id" { type = string }
variable "region" { type = string }
variable "zone" { type = string }
variable "public_access" { type = bool }

variable "web_subnet_cidr" { type = string }
variable "app_subnet_cidr" { type = string }

variable "web_port" { type = number }
variable "app_port" { type = number }

variable "web_image" { type = string }
variable "app_image" { type = string }
variable "use_demo_app" { type = bool }
variable "web_count" { type = number }
variable "app_count" { type = number }
variable "cpu" { type = string }
variable "memory" { type = string }

variable "db_version" { type = string }
variable "db_tier" { type = string }
