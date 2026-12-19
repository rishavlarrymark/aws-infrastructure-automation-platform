# --------------------------------------------------
# SECRETS MANAGER INTERFACE VPC ENDPOINT
# --------------------------------------------------

resource "aws_vpc_endpoint" "secrets_manager" {
  vpc_id            = module.vpc.vpc_id
  service_name      = "com.amazonaws.${var.aws_region}.secretsmanager"
  vpc_endpoint_type = "Interface"

  # Deploy endpoint across application Availability Zones
  subnet_ids = module.vpc.application_subnet_ids

  # Dedicated endpoint security group
  security_group_ids = [
    aws_security_group.secrets_endpoint_sg.id
  ]

  # Resolve standard Secrets Manager DNS privately
  private_dns_enabled = true

  tags = merge(local.common_tags, {
    Name = "${var.rds_name}-secretsmanager-endpoint"
  })
}