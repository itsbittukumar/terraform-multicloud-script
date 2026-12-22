variable "name" { type = string }

variable "region" { type = string }

variable "subscription_id" { type = string }

variable "allowed_cidr" { type = string }

variable "cspm_test" { type = bool }

variable "vm_size" {
  type    = string
  default = "Standard_B2s"
}
