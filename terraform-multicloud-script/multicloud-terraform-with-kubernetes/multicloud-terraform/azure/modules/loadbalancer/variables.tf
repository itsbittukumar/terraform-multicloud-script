variable "name" { type = string }
variable "location" { type = string }
variable "resource_group_name" { type = string }
variable "tags" { type = map(string) }
variable "internal" { type = bool }
variable "port" { type = number }
variable "health_check_path" { type = string }

variable "subnet_id" {
  type    = string
  default = null
}

variable "private_ip" {
  type    = string
  default = null
}
