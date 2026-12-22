variable "name" { type = string }
variable "tier" { type = string }
variable "zone" { type = string }
variable "instance_count" { type = number }
variable "machine_type" { type = string }
variable "subnet_id" { type = string }
variable "port" { type = number }

variable "upstream" {
  type    = string
  default = ""
}

variable "db_host" {
  type    = string
  default = ""
}
