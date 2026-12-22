variable "name" { type = string }
variable "vpc_cidr" { type = string }

variable "subnets" {
  description = "Subnet name => CIDR and AZ index"
  type = map(object({
    tier = string
    cidr = string
    az   = number
  }))
}

variable "flow_log_retention_days" { type = number }
