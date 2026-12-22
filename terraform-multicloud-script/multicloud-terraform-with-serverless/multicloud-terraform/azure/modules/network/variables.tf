variable "name" { type = string }
variable "location" { type = string }
variable "tags" { type = map(string) }
variable "vnet_cidr" { type = string }
variable "web_subnet_cidr" { type = string }
variable "app_subnet_cidr" { type = string }
variable "db_subnet_cidr" { type = string }
