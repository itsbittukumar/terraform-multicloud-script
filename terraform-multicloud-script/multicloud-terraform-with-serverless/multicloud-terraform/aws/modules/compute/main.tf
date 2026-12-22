data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"]
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}

resource "aws_instance" "this" {
  count                  = var.instance_count
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  subnet_id              = var.subnet_ids[0]
  vpc_security_group_ids = [var.security_group_id]
  user_data = replace(templatefile("${path.module}/templates/init.sh.tpl", {
    name     = var.tier
    port     = var.port
    upstream = var.upstream
    db_host  = var.db_host
    db_port  = var.db_port
  }), "\r", "")
  user_data_replace_on_change = true
  metadata_options {
    http_tokens = "required"
  }
  root_block_device {
    encrypted = true
  }
  tags = { Name = "${var.name}-${var.tier}-${count.index + 1}", Tier = var.tier }
}

resource "aws_lb_target_group_attachment" "this" {
  count            = var.instance_count
  target_group_arn = var.target_group_arn
  target_id        = aws_instance.this[count.index].id
}
