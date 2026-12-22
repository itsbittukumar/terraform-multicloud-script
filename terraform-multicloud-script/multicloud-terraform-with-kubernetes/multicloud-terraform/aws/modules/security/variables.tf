variable "name" { type = string }
variable "vpc_id" { type = string }
variable "vpc_cidr" { type = string }
variable "allowed_cidr" { type = string }
variable "web_port" { type = number }
variable "app_port" { type = number }
variable "db_port" { type = number }
variable "cspm_test" { type = bool }

variable "use_internal_lb" {
  type    = bool
  default = true
}
