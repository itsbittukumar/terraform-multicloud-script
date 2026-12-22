output "vpc_id" {
  value = aws_vpc.this.id
}

output "subnet_ids" {
  description = "Tier => list of subnet IDs"
  value = {
    for t in distinct([for s in var.subnets : s.tier]) :
    t => [for k in sort(keys(var.subnets)) : aws_subnet.this[k].id if var.subnets[k].tier == t]
  }
}
