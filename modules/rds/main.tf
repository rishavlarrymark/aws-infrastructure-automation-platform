# RDS DB SUBNET GROUP
# Defines private subnets across at least two Availability Zones.

resource "aws_db_subnet_group" "rds" {
  name        = "${var.name}-subnet-group"
  description = "Private subnet group for ${var.name}"
  subnet_ids  = var.database_subnet_ids

  tags = merge(var.tags, {
    Name = "${var.name}-subnet-group"
  })
}


# RDS SECURITY GROUP
# Controls network access to the PostgreSQL database.

resource "aws_security_group" "rds_sg" {
  name        = "${var.name}-sg"
  description = "Security group for PostgreSQL RDS"
  vpc_id      = var.vpc_id

  tags = merge(var.tags, {
    Name = "${var.name}-sg"
  })
}


# RDS INGRESS RULE
# Allows PostgreSQL traffic only from authorized application security groups.

# RDS INGRESS RULE — EC2 TO RDS POSTGRESQL

resource "aws_vpc_security_group_ingress_rule" "postgres" {
  security_group_id            = aws_security_group.rds_sg.id
  referenced_security_group_id = var.application_security_group_id

  description = "Allow PostgreSQL access from application EC2"
  ip_protocol = "tcp"
  from_port   = 5432
  to_port     = 5432

  tags = local.common_tags
}


# RDS POSTGRESQL DATABASE INSTANCE
# Provisions a private, encrypted PostgreSQL database with automated backups.

resource "aws_db_instance" "rds" {
  # Database identification
  identifier = var.name

  # Database engine configuration
  engine         = "postgres"
  engine_version = var.rds_engine_version
  instance_class = var.rds_instance_class

  # Database name and credentials
  db_name                     = var.rds_name
  username                    = var.rds_username
  manage_master_user_password = true

  # PostgreSQL listening port
  port = 5432

  # Storage configuration
  allocated_storage     = var.rds_allocated_storage
  max_allocated_storage = var.rds_max_allocated_storage
  storage_type          = "gp3"
  storage_encrypted     = true

  # Private network and security configuration
  db_subnet_group_name   = aws_db_subnet_group.rds.name
  vpc_security_group_ids = [aws_security_group.rds_sg.id]
  publicly_accessible    = false

  # Automated backup configuration
  backup_retention_period = var.rds_backup_retention_period

  # Maintenance and availability configuration
  auto_minor_version_upgrade = true
  multi_az                   = var.rds_multi_az

  # Deletion protection
  deletion_protection = var.rds_deletion_protection

  # Final snapshot configuration
  skip_final_snapshot       = var.rds_skip_final_snapshot
  final_snapshot_identifier = var.rds_final_snapshot_identifier

  # Export database logs to CloudWatch
  enabled_cloudwatch_logs_exports = [
    "postgresql",
    "upgrade"
  ]

  # Apply eligible changes during the maintenance window
  apply_immediately = false

  # Apply common and resource-specific tags
  tags = merge(var.tags, {
    Name = var.name
  })

  # Require a final snapshot identifier unless snapshot creation is skipped
  lifecycle {
    precondition {
      condition = (
        var.rds_skip_final_snapshot ||
        var.rds_final_snapshot_identifier != null
      )

      error_message = "Provide a final snapshot identifier unless skip_final_snapshot is true."
    }
  }
}