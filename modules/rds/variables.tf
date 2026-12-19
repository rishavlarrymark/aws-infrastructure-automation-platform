
# -----------------------
# RDS IDENTIFICATION
# -----------------------

variable "name" {
  description = "RDS instance identifier."
  type        = string
}

# -----------------------
# NETWORK CONFIGURATION
# -----------------------

variable "database_subnet_ids" {
  description = "Private database subnet IDs."
  type        = list(string)
}

variable "database_security_group_id" {
  description = "Centrally managed RDS security group ID."
  type        = string
}

# -----------------------
# DATABASE CONFIGURATION
# -----------------------

variable "rds_db_name" {
  description = "Initial PostgreSQL database name."
  type        = string
  default     = "taskmanagement"
}

variable "rds_username" {
  description = "RDS master username."
  type        = string
}

variable "secrets_kms_key_arn" {
  description = "Customer-managed KMS key ARN for RDS credentials."
  type        = string
}

variable "rds_engine_version" {
  description = "PostgreSQL engine version."
  type        = string
}

# -----------------------
# DATABASE INSTANCE CONFIGURATION
# -----------------------

variable "rds_instance_class" {
  description = "RDS instance class."
  type        = string
  default     = "db.t3.micro"
}

# -----------------------
# DATABASE STORAGE CONFIGURATION
# -----------------------

variable "rds_allocated_storage" {
  description = "Initial storage in GiB."
  type        = number
  default     = 20
}

variable "rds_max_allocated_storage" {
  description = "Maximum autoscaled storage in GiB."
  type        = number
  default     = 100
}

# -----------------------
# BACKUP CONFIGURATION
# -----------------------

variable "rds_backup_retention_period" {
  description = "Automated backup retention in days."
  type        = number
  default     = 7
}

# -----------------------
# HIGH AVAILABILITY CONFIGURATION
# -----------------------

variable "rds_multi_az" {
  description = "Enable Multi-AZ deployment."
  type        = bool
  default     = false
}

# -----------------------
# DELETION PROTECTION CONFIGURATION
# -----------------------

variable "rds_deletion_protection" {
  description = "Enable deletion protection."
  type        = bool
  default     = true
}

variable "rds_skip_final_snapshot" {
  description = "Skip final snapshot when deleting."
  type        = bool
  default     = false
}

variable "rds_final_snapshot_identifier" {
  description = "Final snapshot identifier."
  type        = string
  default     = null
}

# -----------------------
# COMMON TAGS
# -----------------------

variable "tags" {
  description = "Common resource tags."
  type        = map(string)
  default     = {}
}
