output "website_url" {
  value = "http://${aws_lb.lb["web"].dns_name}"
}
