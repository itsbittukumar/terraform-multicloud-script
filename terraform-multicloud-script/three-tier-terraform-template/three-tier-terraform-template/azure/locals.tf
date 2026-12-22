locals {
  tags = { Project = var.name, Environment = "pre-prod", ManagedBy = "terraform" }
  tiers = {
    web = { cidr = "10.0.1.0/24", port = 80, source = var.allowed_cidr == "0.0.0.0/0" ? "*" : var.allowed_cidr }
    app = { cidr = "10.0.2.0/24", port = 8080, source = "10.0.1.0/24" }
  }
  app_lb_ip = "10.0.2.100"
  vms = {
    web-1 = { tier = "web", ip = "10.0.1.10", zone = "1" }
    web-2 = { tier = "web", ip = "10.0.1.11", zone = "1" }
    app-1 = { tier = "app", ip = "10.0.2.10", zone = "1" }
    app-2 = { tier = "app", ip = "10.0.2.11", zone = "1" }
  }
}
