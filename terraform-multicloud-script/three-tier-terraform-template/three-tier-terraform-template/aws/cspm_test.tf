resource "aws_security_group" "cspm_test" {
  count       = var.cspm_test ? 1 : 0
  name        = "${var.name}-cspm-test-sg"
  description = "Intentionally insecure, for CSPM testing"
  vpc_id      = aws_vpc.main.id
  dynamic "ingress" {
    for_each = [22, 3389]
    content {
      from_port   = ingress.value
      to_port     = ingress.value
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    }
  }
}
