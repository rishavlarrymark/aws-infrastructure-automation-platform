# EC2 SECURITY GROUP

resource "aws_security_group" "ec2_sg" {
  name        = "${var.name}-sg"
  description = "Security group for ${var.name}"
  vpc_id      = var.vpc_id

  tags = merge(var.tags, {
    Name      = "${var.name}-sg"
    ManagedBy = "Terraform"
  })
}


# EC2 INBOUND RULE — ALB TO NGINX

resource "aws_vpc_security_group_ingress_rule" "https_from_alb" {
  # count = var.alb_security_group_id != null ? 1 : 0
  count = var.enable_alb_ingress ? 1 : 0

  security_group_id            = aws_security_group.ec2_sg.id
  referenced_security_group_id = var.alb_security_group_id

  description = "Allow inbound traffic from ALB to Nginx"
  ip_protocol = "tcp"
  from_port   = var.application_port
  to_port     = var.application_port

  tags = local.common_tags
}

# EC2 OUTBOUND RULE — RDS POSTGRESQL

resource "aws_vpc_security_group_egress_rule" "postgres" {
  security_group_id            = aws_security_group.ec2_sg.id
  referenced_security_group_id = var.rds_security_group_id

  description = "Allow PostgreSQL traffic to RDS"
  ip_protocol = "tcp"
  from_port   = 5432
  to_port     = 5432

  tags = local.common_tags
}

# EC2 OUTBOUND RULE — HTTPS TO INTERNET AND AWS SERVICES

resource "aws_vpc_security_group_egress_rule" "https_ipv4" {
  security_group_id = aws_security_group.ec2_sg.id

  description = "Allow outbound HTTPS traffic"
  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = "tcp"
  from_port   = 443
  to_port     = 443

  tags = local.common_tags
}


# EC2 INSTANCE

resource "aws_instance" "ec2" {
  ami           = var.ec2_ami_id
  instance_type = var.ec2_instance_type

  subnet_id              = var.subnet_id
  vpc_security_group_ids = [aws_security_group.ec2_sg.id]

  iam_instance_profile = var.iam_instance_profile
  key_name             = var.key_name

  associate_public_ip_address = false
  monitoring                  = var.monitoring_enabled

  user_data                   = var.user_data
  user_data_replace_on_change = false

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required"
    http_put_response_hop_limit = 1
  }

  root_block_device {
    volume_size           = var.root_volume_size
    volume_type           = var.root_volume_type
    encrypted             = true
    kms_key_id            = var.ebs_kms_key_id
    delete_on_termination = true

    tags = merge(var.tags, {
      Name = "${var.name}-root-volume"
    })
  }

  tags = merge(var.tags, {
    Name      = var.name
    ManagedBy = "Terraform"
  })

  # APPLICATION DEPLOYMENT CONFIGURATION

  # The backend path and ASGI entry point match the repository structure.
  # Update these values if the application layout changes.

  lifecycle {
    precondition {
      condition = (
        length(var.ssh_allowed_cidrs) == 0 ||
        try(length(trimspace(var.key_name)) > 0, false)
      )

      error_message = "A non-empty key pair name is required when SSH access is enabled."
    }
  }
}


# EC2 INBOUND RULE — RESTRICTED SSH ACCESS

resource "aws_vpc_security_group_ingress_rule" "ssh" {
  for_each = var.ssh_allowed_cidrs

  security_group_id = aws_security_group.ec2_sg.id

  description = "Restricted SSH administration"
  cidr_ipv4   = each.value
  ip_protocol = "tcp"
  from_port   = 22
  to_port     = 22
}