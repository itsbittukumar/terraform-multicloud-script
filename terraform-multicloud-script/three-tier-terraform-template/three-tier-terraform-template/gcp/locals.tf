locals {
  tiers = {
    web = { cidr = "10.0.1.0/24", port = 80, sources = [var.allowed_cidr] }
    app = { cidr = "10.0.2.0/24", port = 8080, sources = ["10.0.1.0/24"] }
  }
  app_lb_ip = "10.0.2.100"
  vms = {
    web-1 = { tier = "web", ip = "10.0.1.10", zone = 0 }
    web-2 = { tier = "web", ip = "10.0.1.11", zone = 0 }
    app-1 = { tier = "app", ip = "10.0.2.10", zone = 0 }
    app-2 = { tier = "app", ip = "10.0.2.11", zone = 0 }
  }
}
