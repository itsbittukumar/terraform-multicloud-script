variable "name" { type = string }
variable "network_id" { type = string }
variable "allowed_cidr" { type = string }
variable "web_subnet_cidr" { type = string }
variable "web_port" { type = number }
variable "app_port" { type = number }
variable "cspm_test" { type = bool }
