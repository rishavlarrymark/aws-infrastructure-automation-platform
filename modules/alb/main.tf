
# -----------------------
# APPLICATION LOAD BALANCER
# -----------------------

resource "aws_lb" "alb" {
  name               = var.name
  internal           = false
  load_balancer_type = "application"
  security_groups    = [var.alb_security_group_id]
  subnets            = var.public_subnet_ids

  enable_deletion_protection = false
  enable_http2               = true
  drop_invalid_header_fields = true

  tags = merge(var.tags, {
    Name = var.name
  })
}

# -----------------------
# TARGET GROUP
# -----------------------

resource "aws_lb_target_group" "application" {
  name        = "${var.name}-tg"
  port        = var.application_port
  protocol    = "HTTPS"
  vpc_id      = var.vpc_id
  target_type = "instance"

  health_check {
    enabled  = true
    protocol = "HTTPS"
    path     = "/health"
    matcher  = "200"
  }

  tags = merge(var.tags, {
    Name = "${var.name}-tg"
  })
}

# # -----------------------
# # HTTPS LISTENER
# # -----------------------

# resource "aws_lb_listener" "https" {
#   load_balancer_arn = aws_lb.alb.arn
#   port              = 443
#   protocol          = "HTTPS"
#   certificate_arn   = var.certificate_arn
#   ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-2021-06"

#   default_action {
#     type             = "forward"
#     target_group_arn = aws_lb_target_group.application.arn
#   }

#   tags = var.tags
# }

# -----------------------
# HTTP LISTENER
# -----------------------

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.application.arn
  }

  tags = var.tags
}