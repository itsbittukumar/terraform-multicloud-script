locals {
  lbs = {
    web = { internal = false, port = 80, subnets = "public", sg = aws_security_group.public_lb.id }
    app = { internal = true, port = 8080, subnets = "app", sg = aws_security_group.internal_lb.id }
  }
}

resource "aws_lb" "lb" {
  for_each           = local.lbs
  name               = "${var.name}-${each.key}-alb"
  internal           = each.value.internal
  load_balancer_type = "application"
  security_groups    = [each.value.sg]
  subnets            = [for i in [0, 1] : aws_subnet.s["${each.value.subnets}-${i}"].id]
  depends_on         = [aws_route_table_association.a]
}

resource "aws_lb_target_group" "tg" {
  for_each = local.lbs
  name     = "${var.name}-${each.key}-tg"
  port     = each.value.port
  protocol = "HTTP"
  vpc_id   = aws_vpc.main.id
  health_check {
    path = "/health"
  }
}

resource "aws_lb_listener" "l" {
  for_each          = local.lbs
  load_balancer_arn = aws_lb.lb[each.key].arn
  port              = each.value.port
  protocol          = "HTTP"
  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.tg[each.key].arn
  }
}

resource "aws_lb_target_group_attachment" "web" {
  count            = 2
  target_group_arn = aws_lb_target_group.tg["web"].arn
  target_id        = aws_instance.web[count.index].id
}

resource "aws_lb_target_group_attachment" "app" {
  count            = 2
  target_group_arn = aws_lb_target_group.tg["app"].arn
  target_id        = aws_instance.app[count.index].id
}
