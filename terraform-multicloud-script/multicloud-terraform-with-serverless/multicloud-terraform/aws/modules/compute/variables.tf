variable "name" { type = string }
variable "tier" { type = string }
variable "instance_count" { type = number }
variable "instance_type" { type = string }
variable "subnet_ids" { type = list(string) }
variable "security_group_id" { type = string }
variable "target_group_arn" { type = string }
variable "port" { type = number }

variable "upstream" {
  type    = string
  default = ""
}

variable "db_host" {
  type    = string
  default = ""
}

variable "db_port" {
  type    = number
  default = 5432
}
