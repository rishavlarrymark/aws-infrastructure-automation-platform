# ======================
# ALB SECURITY GROUP
# ======================

resource "aws_security_group" "alb_sg" {
  name        = "${var.name}-alb-sg"
  description = "Allow HTTPS traffic to ALB"
  vpc_id      = var.vpc_id

  tags = merge(var.tags, {
    Name = "${var.name}-alb-sg"
  })
}


# =====================
# ALB INBOUND RULES
# =====================

# Allow HTTPS traffic from the internet
resource "aws_vpc_security_group_ingress_rule" "https" {
  security_group_id = aws_security_group.alb_sg.id
  description       = "HTTPS inbound traffic"

  ip_protocol = "tcp"
  from_port   = 443
  to_port     = 443
  cidr_ipv4   = "0.0.0.0/0"
}

# Allow HTTP traffic only for HTTPS redirection
resource "aws_vpc_security_group_ingress_rule" "http" {
  security_group_id = aws_security_group.alb_sg.id
  description       = "HTTP traffic for HTTPS redirect only"

  ip_protocol = "tcp"
  from_port   = 80
  to_port     = 80
  cidr_ipv4   = "0.0.0.0/0"
}


# =====================
# ALB OUTBOUND RULE
# =====================

# Allow ALB to forward traffic only to application instances
# on port 8000 using the application security group reference
resource "aws_vpc_security_group_egress_rule" "application" {
  security_group_id            = aws_security_group.alb_sg.id
  referenced_security_group_id = var.application_security_group_id
  description                  = "Allow ALB traffic to application instances"

  ip_protocol = "tcp"
  from_port   = 8443
  to_port     = 8443
}


# ======================================
# APPLICATION LOAD BALANCER (ALB)
# ======================================

# Create an internet-facing ALB across public subnets
resource "aws_lb" "alb" {
  name               = "${var.name}-alb"
  internal           = false
  load_balancer_type = "application"

  security_groups = [
    aws_security_group.alb_sg.id
  ]

  subnets = var.public_subnet_ids

  # Production security settings
  enable_deletion_protection = true
  enable_http2               = true
  drop_invalid_header_fields = true
  desync_mitigation_mode     = "strictest"

  tags = merge(var.tags, {
    Name = "${var.name}-alb"
  })
}


# ======================
# ALB TARGET GROUP
# ======================

# Register application EC2 instances on port 8443
resource "aws_lb_target_group" "app" {
  name        = "${var.name}-tg"
  port        = 8443
  protocol    = "HTTPS"
  vpc_id      = var.vpc_id
  target_type = "instance"

  # Allow connections to drain before deregistering targets
  deregistration_delay = 30

  # Application health check
  health_check {
    enabled             = true
    protocol            = "HTTPS"
    path                = "/health"
    port                = "traffic-port"
    matcher             = "200"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 3
    unhealthy_threshold = 3
  }

  tags = merge(var.tags, {
    Name = "${var.name}-tg"
  })
}


# ====================
# HTTPS LISTENER
# ====================

# Accept HTTPS traffic and forward it to the application target group
resource "aws_lb_listener" "https" {
  count             = var.certificate_arn != null ? 1 : 0
  load_balancer_arn = aws_lb.alb.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-2021-06"
  certificate_arn   = var.certificate_arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app.arn
  }
}


# =====================================
# HTTP TO HTTPS REDIRECT LISTENER
# =====================================

# Redirect all HTTP requests to HTTPS
resource "aws_lb_listener" "http_redirect" {
  load_balancer_arn = aws_lb.alb.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = "redirect"

    redirect {
      port        = "443"
      protocol    = "HTTPS"
      status_code = "HTTP_301"
    }
  }
}