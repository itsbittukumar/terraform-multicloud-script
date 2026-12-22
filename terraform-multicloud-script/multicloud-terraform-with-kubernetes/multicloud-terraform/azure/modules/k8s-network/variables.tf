variable "name" { type = string }
variable "location" { type = string }
variable "tags" { type = map(string) }
variable "vnet_cidr" { type = string }
variable "nodes_subnet_cidr" { type = string }
variable "db_subnet_cidr" { type = string }
