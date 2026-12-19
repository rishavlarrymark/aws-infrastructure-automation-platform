# -----------------------
# RDS SUBNET GROUP
# -----------------------

resource "aws_db_subnet_group" "rds" {
  name        = "${var.name}-subnet-group"
  description = "Database subnet group for ${var.name}"
  subnet_ids  = var.database_subnet_ids

  tags = merge(var.tags, {
    Name = "${var.name}-subnet-group"
  })
}

# -----------------------
# RDS POSTGRESQL INSTANCE
# -----------------------

resource "aws_db_instance" "rds" {
  identifier = var.name

  engine         = "postgres"
  engine_version = var.rds_engine_version
  instance_class = var.rds_instance_class

  db_name                       = var.rds_db_name
  username                      = var.rds_username
  master_user_secret_kms_key_id = var.secrets_kms_key_arn

  manage_master_user_password = true

  port = 5432

  # -----------------------
  # STORAGE CONFIGURATION
  # -----------------------

  allocated_storage     = var.rds_allocated_storage
  max_allocated_storage = var.rds_max_allocated_storage
  storage_type          = "gp3"
  storage_encrypted     = true

  # -----------------------
  # NETWORK CONFIGURATION
  # -----------------------

  db_subnet_group_name   = aws_db_subnet_group.rds.name
  vpc_security_group_ids = [var.database_security_group_id]
  publicly_accessible    = false

  # -----------------------
  # BACKUP CONFIGURATION
  # -----------------------

  backup_retention_period = var.rds_backup_retention_period
  copy_tags_to_snapshot   = true

  # -----------------------
  # AVAILABILITY & MAINTENANCE
  # -----------------------

  multi_az                   = var.rds_multi_az
  auto_minor_version_upgrade = true
  apply_immediately          = false

  # -----------------------
  # DELETION PROTECTION
  # -----------------------

  deletion_protection       = var.rds_deletion_protection
  skip_final_snapshot       = var.rds_skip_final_snapshot
  final_snapshot_identifier = var.rds_final_snapshot_identifier

  # -----------------------
  # CLOUDWATCH LOG EXPORTS
  # -----------------------

  enabled_cloudwatch_logs_exports = [
    "postgresql",
    "upgrade"
  ]

  # -----------------------
  # RESOURCE TAGS
  # -----------------------

  tags = merge(var.tags, {
    Name = var.name
  })

  # -----------------------
  # LIFECYCLE VALIDATION
  # -----------------------

  lifecycle {
    precondition {
      condition = (
        var.rds_skip_final_snapshot ||
        (
          var.rds_final_snapshot_identifier != null &&
          trimspace(var.rds_final_snapshot_identifier) != ""
        )
      )
      error_message = "A final snapshot identifier is required when final snapshots are enabled."
    }
  }
}