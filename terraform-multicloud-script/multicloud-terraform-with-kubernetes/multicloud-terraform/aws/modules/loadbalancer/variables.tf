variable "name" { type = string }
variable "internal" { type = bool }
variable "port" { type = number }
variable "vpc_id" { type = string }
variable "subnet_ids" { type = list(string) }
variable "security_group_id" { type = string }
variable "health_check_path" { type = string }

variable "target_type" {
  type    = string
  default = "instance"
}
