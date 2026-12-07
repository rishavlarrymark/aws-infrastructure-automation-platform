
# ---------------------------------
# ENVIRONMENT CONFIGURATION
# ---------------------------------
variable "environment" {
  description = "Deployment environment."
  type        = string

  validation {
    condition     = contains(["dev", "stage", "prod"], var.environment)
    error_message = "Environment must be dev, stage, or prod."
  }
}

# --------------------------------
# AWS REGION CONFIGURATION
# --------------------------------
variable "aws_region" {
  description = "AWS region for infrastructure deployment."
  type        = string
  default     = "ap-south-1"
}

variable "aws_account_id" {
  description = "Expected AWS account ID."
  type        = string
}

# --------------------------------
# VPC NETWORK CONFIGURATION
# --------------------------------

variable "vpc_name" {
  description = "Name prefix for the VPC infrastructure."
  type        = string
}

variable "vpc_cidr_block" {
  description = "CIDR block for the VPC."
  type        = string
}

variable "availability_zones" {
  description = "Availability Zones used for VPC subnet deployment."
  type        = list(string)
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets hosting internet-facing resources."
  type        = list(string)
}

variable "app_subnet_cidrs" {
  description = "CIDR blocks for private application subnets."
  type        = list(string)
}

variable "db_subnet_cidrs" {
  description = "CIDR blocks for private database subnets."
  type        = list(string)
}




# ----------------------------------------
# IAM ROLE AND PERMISSION CONFIGURATION
# ----------------------------------------

variable "iam_role_name" {
  description = "IAM role name assigned to application EC2 instances."
  type        = string
}

variable "iam_service_principal" {
  description = "AWS service permitted to assume the IAM role."
  type        = string
  default     = "ec2.amazonaws.com"
}

variable "iam_policy_actions" {
  description = "ECR repository-level actions granted to the application EC2 role."
  type        = list(string)
}

variable "ecr_repository_name" {
  description = "Amazon ECR repository name containing the application image."
  type        = string
}




# --------------------------------
# S3 STORAGE CONFIGURATION
# --------------------------------

variable "s3_bucket_name" {
  description = "Globally unique S3 bucket name for the environment."
  type        = string
}

variable "s3_noncurrent_version_expiration_days" {
  description = "Number of days before noncurrent S3 object versions expire."
  type        = number
  default     = 90

  validation {
    condition     = var.s3_noncurrent_version_expiration_days >= 1
    error_message = "S3 noncurrent version expiration must be at least one day."
  }
}




# --------------------------------
# RDS DATABASE CONFIGURATION
# --------------------------------

variable "rds_name" {
  description = "Unique identifier for the PostgreSQL RDS database."
  type        = string
}

variable "rds_username" {
  description = "Master username for RDS database authentication."
  type        = string
}

variable "rds_engine_version" {
  description = "Approved PostgreSQL engine version for the database."
  type        = string
}

variable "rds_instance_class" {
  description = "Compute instance class for the RDS database."
  type        = string
}

variable "rds_allocated_storage" {
  description = "Initial allocated RDS storage capacity in GiB."
  type        = number
}

variable "rds_max_allocated_storage" {
  description = "Maximum RDS storage capacity for storage autoscaling in GiB."
  type        = number
}

variable "rds_backup_retention_period" {
  description = "Number of days to retain automated RDS backups."
  type        = number
  default     = 35

  validation {
    condition     = var.rds_backup_retention_period >= 1 && var.rds_backup_retention_period <= 35
    error_message = "RDS backup retention must be between 1 and 35 days."
  }
}




# --------------------------------------------
# EC2 COMPUTE AND CONTAINER CONFIGURATION
# --------------------------------------------

# EC2 IDENTIFICATION
variable "ec2_name" {
  description = "Name prefix for the application EC2 instance and security group."
  type        = string
}

# SECURITY CONFIGURATION
variable "ssh_allowed_cidrs" {
  description = "Approved IPv4 CIDRs permitted to access EC2 through SSH."
  type        = set(string)
  default     = []
}

variable "key_name" {
  description = "Existing EC2 key pair name, required only when SSH access is enabled."
  type        = string
  default     = null
  nullable    = true
}

# AMI CONFIGURATION
variable "ec2_ami_id" {
  description = "Approved EC2 AMI ID for the selected AWS region."
  type        = string

  validation {
    condition     = can(regex("^ami-[0-9a-fA-F]+$", var.ec2_ami_id))
    error_message = "Provide a valid-looking EC2 AMI ID."
  }
}

# COMPUTE CONFIGURATION
variable "ec2_instance_type" {
  description = "EC2 instance type selected for the environment."
  type        = string
}

# MONITORING CONFIGURATION
variable "monitoring_enabled" {
  description = "Enable detailed CloudWatch monitoring for the EC2 instance."
  type        = bool
  default     = true
}

# STORAGE CONFIGURATION
variable "root_volume_size" {
  description = "Size of the EC2 root EBS volume in GiB."
  type        = number
  default     = 30
}

variable "root_volume_type" {
  description = "EBS volume type used for the EC2 root volume."
  type        = string
  default     = "gp3"
}

variable "ebs_kms_key_id" {
  description = "Optional KMS key ID or ARN used to encrypt the EC2 root EBS volume."
  type        = string
  default     = null
  nullable    = true
}

# CONTAINER REGISTRY CONFIGURATION
variable "ecr_registry" {
  description = "Amazon ECR registry URL containing the application image."
  type        = string

  validation {
    condition     = length(trimspace(var.ecr_registry)) > 0
    error_message = "The ECR registry URL must not be empty."
  }
}

variable "image_name" {
  description = "Docker application image repository name."
  type        = string
  default     = "task-management-api"
}

variable "image_tag" {
  description = "Docker application image tag deployed to EC2."
  type        = string
}

# APPLICATION NETWORK CONFIGURATION
variable "application_port" {
  description = "HTTPS port exposed by Nginx to the Application Load Balancer."
  type        = number
  default     = 8443

  validation {
    condition     = var.application_port >= 1 && var.application_port <= 65535
    error_message = "Application port must be between 1 and 65535."
  }
}




# --------------------------------
# ALB CONFIGURATION
# --------------------------------

# ALB IDENTIFICATION
variable "alb_name" {
  description = "Name prefix for ALB resources."
  type        = string
}

# HTTPS CERTIFICATE CONFIGURATION
variable "certificate_arn" {
  description = "ACM certificate ARN; null disables HTTPS in LocalStack."
  type        = string
  default     = null
  nullable    = true
}




# --------------------------------
# AUTO SCALING GROUP CONFIGURATION
# --------------------------------

# ASG IDENTIFICATION
variable "asg_name" {
  description = "Name prefix for the application Auto Scaling Group."
  type        = string
}

# LAUNCH TEMPLATE CONFIGURATION
variable "app_root_device_name" {
  description = "Root device name of the AMI used by the Launch Template."
  type        = string
}

# AUTO SCALING CAPACITY
variable "asg_min_size" {
  description = "Minimum number of application EC2 instances."
  type        = number
  default     = 2
}

variable "asg_desired_capacity" {
  description = "Desired number of application EC2 instances."
  type        = number
  default     = 2
}

variable "asg_max_size" {
  description = "Maximum number of application EC2 instances."
  type        = number
  default     = 4
}

# ASG HEALTH CHECK CONFIGURATION
variable "asg_health_check_grace_period" {
  description = "Grace period before ASG starts evaluating instance health."
  type        = number
  default     = 300
}

variable "asg_instance_warmup" {
  description = "Time allowed for newly launched instances to stabilize."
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
