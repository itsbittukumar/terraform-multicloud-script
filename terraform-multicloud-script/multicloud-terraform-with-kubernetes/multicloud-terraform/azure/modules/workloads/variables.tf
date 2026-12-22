variable "name" { type = string }
variable "namespace" { type = string }
variable "allowed_cidr" { type = string }
variable "web_port" { type = number }
variable "app_port" { type = number }
variable "web_replicas" { type = number }
variable "app_replicas" { type = number }
variable "web_image" { type = string }
variable "app_image" { type = string }
variable "use_demo_app" { type = bool }
variable "health_check_path" { type = string }
variable "db_host" { type = string }
variable "db_port" { type = number }

variable "web_service_annotations" {
  description = "Cloud specific annotations for the public load balancer Service"
  type        = map(string)
  default     = {}
}
