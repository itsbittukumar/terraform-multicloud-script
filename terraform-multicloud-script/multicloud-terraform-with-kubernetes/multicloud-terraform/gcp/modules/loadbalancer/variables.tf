variable "name" { type = string }
variable "region" { type = string }
variable "internal" { type = bool }
variable "port" { type = number }
variable "health_check_path" { type = string }
variable "instance_group" { type = string }

variable "network_id" {
  type    = string
  default = null
}

variable "subnet_id" {
  type    = string
  default = null
}

variable "private_ip" {
  type    = string
  default = null
}
