# -----------------------------------------------------------
# CENTRALIZED SECURITY GROUPS
# Architecture: ALB -> EC2/Nginx -> Docker/FastAPI -> RDS
# ------------------------------------------------------------

# ---------------------------
# ALB SECURITY GROUP
# ---------------------------

resource "aws_security_group" "alb_sg" {
  name        = "${var.alb_name}-alb-sg"
  description = "Security group for application load balancer"
  vpc_id      = module.vpc.vpc_id

  ingress = []
  egress  = []

  tags = merge(local.common_tags, {
    Name = "${var.alb_name}-sg"
  })
}

# -------------------------------------
# APPLICATION EC2 SECURITY GROUP
# -------------------------------------

resource "aws_security_group" "ec2_sg" {
  name        = "${var.ec2_name}-ec2-sg"
  description = "Security group for application EC2 instances and Nginx"
  vpc_id      = module.vpc.vpc_id

  ingress = []
  egress  = []

  tags = merge(local.common_tags, {
    Name = "${var.ec2_name}-sg"
  })
}

# ------------------------------
# DATABASE SECURITY GROUP
# ------------------------------

resource "aws_security_group" "rds_sg" {
  name        = "${var.rds_name}-rds-sg"
  description = "Security group for PostgreSQL RDS"
  vpc_id      = module.vpc.vpc_id

  ingress = []
  egress  = []

  tags = merge(local.common_tags, {
    Name = "${var.rds_name}-sg"
  })

  lifecycle {
    create_before_destroy = true
  }
}


# ---------------------
# ALB INGRESS RULES
# ---------------------

# Allow HTTPS traffic from the internet

resource "aws_vpc_security_group_ingress_rule" "alb_https" {
  security_group_id = aws_security_group.alb_sg.id

  description = "Allow public HTTPS traffic"
  cidr_ipv4   = "0.0.0.0/0"

  ip_protocol = "tcp"
  from_port   = 443
  to_port     = 443

  tags = local.common_tags
}

# Allow HTTP traffic from public internet only for HTTPS redirection 

resource "aws_vpc_security_group_ingress_rule" "alb_http" {
  security_group_id = aws_security_group.alb_sg.id

  description = "Allow HTTP traffic for HTTPS redirection"
  cidr_ipv4   = "0.0.0.0/0"

  ip_protocol = "tcp"
  from_port   = 80
  to_port     = 80

  tags = local.common_tags
}


# --------------------------
# ALB OUTBOUND(EGRESS) RULE
# --------------------------
# Allow ALB to forward traffic only to Nginx on application EC2 instances on port 8443 using the application security group as reference.

resource "aws_vpc_security_group_egress_rule" "application" {
  security_group_id            = aws_security_group.alb_sg.id
  referenced_security_group_id = aws_security_group.ec2_sg.id
  description                  = "Allow ALB traffic to application instances"

  ip_protocol = "tcp"
  from_port   = 8443
  to_port     = 8443
}


# --------------------------------
# APPLICATION EC2 INGRESS RULES
# --------------------------------

# EC2 INBOUND RULE — ALB TO NGINX

resource "aws_vpc_security_group_ingress_rule" "https_from_alb" {
  security_group_id            = aws_security_group.ec2_sg.id
  referenced_security_group_id = aws_security_group.alb_sg.id

  description = "Allow inbound application traffic only from ALB"

  ip_protocol = "tcp"
  from_port   = var.application_port
  to_port     = var.application_port
}


# ------------------------------------------
# APPLICATION EC2 EGRESS(OUTBOUND) RULES
# -------------------------------------------

# EC2 OUTBOUND RULE — RDS POSTGRESQL

resource "aws_vpc_security_group_egress_rule" "application_to_database" {
  security_group_id            = aws_security_group.ec2_sg.id
  referenced_security_group_id = aws_security_group.rds_sg.id

  description = "Allow PostgreSQL traffic from application instances to RDS"

  ip_protocol = "tcp"
  from_port   = 5432
  to_port     = 5432

  tags = local.common_tags
}

# EC2 OUTBOUND RULE — HTTPS TO INTERNET and AWS SERVICES and required external HTTPS endpoints

resource "aws_vpc_security_group_egress_rule" "application_https" {
  security_group_id = aws_security_group.ec2_sg.id

  description = "Allow outbound HTTPS for AWS services and required dependencies"

  cidr_ipv4   = "0.0.0.0/0"
  ip_protocol = "tcp"
  from_port   = 443
  to_port     = 443

  tags = local.common_tags
}


# --------------------------------
# DATABASE RDS INGRESS RULES
# --------------------------------

# Allows PostgreSQL traffic only from authorized application ec2 security groups.
# RDS INGRESS RULE — EC2 TO RDS POSTGRESQL

resource "aws_vpc_security_group_ingress_rule" "database_from_application" {
  security_group_id            = aws_security_group.rds_sg.id
  referenced_security_group_id = aws_security_group.ec2_sg.id

  description = "Allow PostgreSQL access only from application instances"

  ip_protocol = "tcp"
  from_port   = 5432
  to_port     = 5432

  tags = local.common_tags
}



# -------------------------------------------
# EC2 INBOUND RULE - RESTRICTED SSH ACCESS
# -------------------------------------------

# SSH ACCESS TO APPLICATION EC2

resource "aws_vpc_security_group_ingress_rule" "ssh" {
  for_each = var.ssh_allowed_cidrs

  security_group_id = aws_security_group.ec2_sg.id

  description = "SSH access from trusted administrator IP"
  cidr_ipv4   = each.value

  ip_protocol = "tcp"
  from_port   = 22
  to_port     = 22

  tags = local.common_tags
}



# -------------------------------------
# SECRETS MANAGER ENDPOINT SECURITY GROUP
# -------------------------------------

resource "aws_security_group" "secrets_endpoint_sg" {
  name        = "${var.ec2_name}-secrets-endpoint-sg"
  description = "Security group for Secrets Manager VPC endpoint"
  vpc_id      = module.vpc.vpc_id

  ingress = []
  egress  = []

  tags = merge(local.common_tags, {
    Name = "${var.ec2_name}-secrets-endpoint-sg"
  })
}

# -------------------------------------
# EC2 → SECRETS ENDPOINT (HTTPS)
# -------------------------------------

resource "aws_vpc_security_group_egress_rule" "ec2_to_secrets_endpoint" {
  security_group_id            = aws_security_group.ec2_sg.id
  referenced_security_group_id = aws_security_group.secrets_endpoint_sg.id

  description = "Allow HTTPS from application EC2 to Secrets Manager endpoint"
  ip_protocol = "tcp"
  from_port   = 443
  to_port     = 443
}

# -------------------------------------
# SECRETS ENDPOINT ← EC2 (HTTPS)
# -------------------------------------

resource "aws_vpc_security_group_ingress_rule" "secrets_endpoint_from_ec2" {
  security_group_id            = aws_security_group.secrets_endpoint_sg.id
  referenced_security_group_id = aws_security_group.ec2_sg.id

  description = "Allow HTTPS from application EC2 instances"
  ip_protocol = "tcp"
  from_port   = 443
  to_port     = 443
}