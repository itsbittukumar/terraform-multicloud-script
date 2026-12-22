variable "name" { type = string }
variable "location" { type = string }
variable "resource_group_name" { type = string }
variable "tags" { type = map(string) }
variable "subnet_id" { type = string }
variable "api_allowed_cidr" { type = string }
variable "node_vm_size" { type = string }
variable "node_count" { type = number }
variable "service_cidr" { type = string }
variable "dns_service_ip" { type = string }
variable "pod_cidr" { type = string }

variable "kubernetes_version" {
  type    = string
  default = null
}
