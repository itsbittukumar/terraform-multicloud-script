variable "name" { type = string }
variable "region" { type = string }
variable "log_retention_days" { type = number }

variable "services" {
  type = map(object({
    image             = string
    command           = list(string)
    port              = number
    cpu               = number
    memory            = number
    count             = number
    env               = map(string)
    subnet_ids        = list(string)
    security_group_id = string
    target_group_arn  = optional(string)
    expose            = optional(bool, false)
  }))
}
