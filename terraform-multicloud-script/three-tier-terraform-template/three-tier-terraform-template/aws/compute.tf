resource "aws_instance" "web" {
  count                  = 2
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.s["web-0"].id
  vpc_security_group_ids = [aws_security_group.web.id]
  user_data = replace(templatefile("${path.module}/../scripts/init.sh.tpl", {
    name = "web", port = 80, db_host = "",
    upstream = "http://${aws_lb.lb["app"].dns_name}:8080"
  }), "\r", "")
  metadata_options {
    http_tokens = "required"
  }
  root_block_device {
    encrypted = true
  }
  tags       = { Name = "${var.name}-web-${count.index + 1}", Tier = "web" }
  depends_on = [aws_route_table_association.a]
}

resource "aws_instance" "app" {
  count                  = 2
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.s["app-0"].id
  vpc_security_group_ids = [aws_security_group.app.id]
  user_data = replace(templatefile("${path.module}/../scripts/init.sh.tpl", {
    name = "app", port = 8080, upstream = "", db_host = aws_db_instance.db.address
  }), "\r", "")
  metadata_options {
    http_tokens = "required"
  }
  root_block_device {
    encrypted = true
  }
  tags       = { Name = "${var.name}-app-${count.index + 1}", Tier = "app" }
  depends_on = [aws_route_table_association.a]
}
