variable "name" { type = string }
variable "subnet_ids" { type = list(string) }
variable "node_subnet_ids" { type = list(string) }
variable "api_allowed_cidr" { type = string }
variable "node_instance_type" { type = string }
variable "node_count" { type = number }
variable "node_max_count" { type = number }

variable "kubernetes_version" {
  type    = string
  default = null
}
