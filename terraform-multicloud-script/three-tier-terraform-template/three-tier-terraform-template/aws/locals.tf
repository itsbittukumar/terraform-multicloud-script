locals {
  subnets = {
    public-0 = { cidr = "10.0.1.0/24", az = 0 }
    public-1 = { cidr = "10.0.2.0/24", az = 1 }
    web-0    = { cidr = "10.0.11.0/24", az = 0 }
    app-0    = { cidr = "10.0.21.0/24", az = 0 }
    app-1    = { cidr = "10.0.22.0/24", az = 1 }
    db-0     = { cidr = "10.0.31.0/24", az = 0 }
    db-1     = { cidr = "10.0.32.0/24", az = 1 }
  }
}
