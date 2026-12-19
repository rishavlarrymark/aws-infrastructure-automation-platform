
# --------------------------------------------------
# ENVIRONMENT CONFIGURATION
# --------------------------------------------------

variable "environment" {
  description = "Deployment environment (dev, stage, or prod)."
  type        = string

  validation {
    condition     = contains(["dev", "stage", "prod"], var.environment)
    error_message = "Environment must be dev, stage, or prod."
  }
}

variable "aws_region" {
  description = "AWS region where the infrastructure will be deployed."
  type        = string
  default     = "ap-south-1"
}

variable "project_name" {
  description = "Name of the project used for resource naming and identification."
  type        = string
}


# --------------------------------------------------
# VPC & NETWORK CONFIGURATION
# --------------------------------------------------

# VPC IDENTIFICATION
variable "vpc_name" {
  description = "Name assigned to the VPC."
  type        = string
}

variable "vpc_cidr_block" {
  description = "Primary IPv4 CIDR block allocated to the VPC."
  type        = string
}

# AVAILABILITY ZONES
variable "availability_zones" {
  description = "Availability Zones used to distribute network resources."
  type        = list(string)
}

# SUBNET CONFIGURATION
variable "public_subnet_cidrs" {
  description = "CIDR blocks assigned to public subnets."
  type        = list(string)
}

variable "app_subnet_cidrs" {
  description = "CIDR blocks assigned to private application subnets."
  type        = list(string)
}

variable "db_subnet_cidrs" {
  description = "CIDR blocks assigned to private database subnets."
  type        = list(string)
}

# NAT GATEWAY
variable "enable_nat_gateway" {
  description = "Whether to provision a NAT Gateway for private subnet internet access."
  type        = bool
  default     = false
}




# --------------------------------------------------
# IAM & ECR CONFIGURATION
# --------------------------------------------------

# IAM ROLE
variable "iam_role_name" {
  description = "Name of the IAM role attached to application EC2 instances."
  type        = string
}

variable "iam_service_principal" {
  description = "AWS service principal allowed to assume the IAM role."
  type        = string
  default     = "ec2.amazonaws.com"
}

# IAM POLICY PERMISSIONS
variable "iam_policy_actions" {
  description = "List of ECR API actions permitted by the application IAM policy."
  type        = list(string)
}

# ECR REPOSITORY
variable "ecr_repository_name" {
  description = "Name of the Amazon ECR repository containing application images."
  type        = string
}




# --------------------------------------------------
# S3 STORAGE CONFIGURATION
# --------------------------------------------------

variable "s3_bucket_name" {
  description = "Globally unique name of the S3 bucket used by the application."
  type        = string
}

variable "s3_noncurrent_version_expiration_days" {
  description = "Number of days before noncurrent S3 object versions expire."
  type        = number
  default     = 90
}




# --------------------------------------------------
# RDS DATABASE CONFIGURATION
# --------------------------------------------------

# DATABASE IDENTIFICATION
variable "rds_name" {
  description = "Identifier assigned to the Amazon RDS database instance."
  type        = string
}

variable "rds_db_name" {
  description = "Name of the initial database created in the RDS PostgreSQL instance."
  type        = string
}

# DATABASE AUTHENTICATION
variable "rds_username" {
  description = "Master username for the RDS PostgreSQL database."
  type        = string
}

# DATABASE ENGINE & COMPUTE
variable "rds_engine_version" {
  description = "PostgreSQL engine version used by the RDS instance."
  type        = string
}

variable "rds_instance_class" {
  description = "Compute instance class used by the RDS database."
  type        = string
}

# DATABASE STORAGE
variable "rds_allocated_storage" {
  description = "Initial allocated database storage capacity in GiB."
  type        = number
}

variable "rds_max_allocated_storage" {
  description = "Maximum storage capacity in GiB for RDS storage autoscaling."
  type        = number
}

# BACKUP & AVAILABILITY
variable "rds_backup_retention_period" {
  description = "Number of days automated RDS backups are retained. Set to 0 to disable automated backups."
  type        = number
  default     = 35
}

variable "rds_multi_az" {
  description = "Whether to enable Multi-AZ deployment for database high availability."
  type        = bool
  default     = false
}

# DELETION & SNAPSHOT CONFIGURATION
variable "rds_deletion_protection" {
  description = "Whether to prevent accidental deletion of the RDS database."
  type        = bool
  default     = true
}

variable "rds_skip_final_snapshot" {
  description = "Whether to skip the final database snapshot when deleting the RDS instance."
  type        = bool
  default     = false
}

variable "rds_final_snapshot_identifier" {
  description = "Identifier assigned to the final RDS snapshot when final snapshots are enabled."
  type        = string
}




# --------------------------------------------------
# APPLICATION & EC2 CONFIGURATION
# --------------------------------------------------

# EC2 INSTANCE
variable "ec2_name" {
  description = "Name assigned to the application EC2 resources."
  type        = string
}

variable "ec2_ami_id" {
  description = "AMI ID used to launch application EC2 instances."
  type        = string
}

variable "ec2_instance_type" {
  description = "EC2 instance type used by the application Auto Scaling Group."
  type        = string
}

# SSH ACCESS
variable "key_name" {
  description = "Optional EC2 key pair name for administrative SSH access."
  type        = string
  default     = null
  nullable    = true
}

variable "ssh_allowed_cidrs" {
  description = "CIDR ranges permitted to establish SSH connections to application instances."
  type        = set(string)
  default     = []
}

# CONTAINER IMAGE
variable "ecr_registry" {
  description = "Amazon ECR registry URL used to authenticate and pull application images."
  type        = string
}

variable "image_name" {
  description = "Name of the application container image stored in ECR."
  type        = string
  default     = "task-management-api"
}

variable "image_tag" {
  description = "Tag identifying the application container image version to deploy."
  type        = string
}

variable "application_port" {
  description = "Port on which the application container receives traffic."
  type        = number
  default     = 8443
}




# --------------------------------------------------
# APPLICATION LOAD BALANCER CONFIGURATION
# --------------------------------------------------

variable "alb_name" {
  description = "Name assigned to the Application Load Balancer."
  type        = string
}




# --------------------------------------------------
# AUTO SCALING GROUP CONFIGURATION
# --------------------------------------------------

# ASG IDENTIFICATION
variable "asg_name" {
  description = "Name assigned to the application Auto Scaling Group."
  type        = string
}

# LAUNCH TEMPLATE CONFIGURATION
variable "app_root_device_name" {
  description = "Root block device name used by the application EC2 instances."
  type        = string
  default     = "/dev/xvda"
}

# AUTO SCALING CAPACITY
variable "asg_min_size" {
  description = "Minimum number of EC2 instances maintained by the Auto Scaling Group."
  type        = number
}

variable "asg_desired_capacity" {
  description = "Desired number of EC2 instances maintained by the Auto Scaling Group."
  type        = number
}

variable "asg_max_size" {
  description = "Maximum number of EC2 instances allowed in the Auto Scaling Group."
  type        = number
}

# HEALTH CHECK & INSTANCE WARMUP
variable "asg_health_check_grace_period" {
  description = "Time in seconds the Auto Scaling Group waits before checking a newly launched instance's health."
  type        = number
  default     = 300
}

variable "asg_instance_warmup" {
  description = "Time in seconds a newly launched instance needs to warm up before contributing to scaling metrics."
  type        = number
  default     = 300
}




# --------------------------------
# COMMON RESOURCE TAGS
# --------------------------------

variable "tags" {
  description = "Common tags applied to environment infrastructure resources."
  type        = map(string)
  default     = {}
}