variable "name" { type = string }
variable "tier" { type = string }
variable "location" { type = string }
variable "resource_group_name" { type = string }
variable "tags" { type = map(string) }
variable "instance_count" { type = number }
variable "vm_size" { type = string }
variable "subnet_id" { type = string }
variable "backend_pool_id" { type = string }
variable "port" { type = number }

variable "upstream" {
  type    = string
  default = ""
}

variable "db_host" {
  type    = string
  default = ""
}
