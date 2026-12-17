
# -----------------------
# EC2 IDENTIFICATION
# -----------------------

variable "name" {
  description = "EC2 instance name."
  type        = string
}

# -----------------------
# NETWORK CONFIGURATION
# -----------------------

variable "subnet_id" {
  description = "Private subnet ID."
  type        = string
}

variable "associate_public_ip_address" {
  description = "Associate public IP address."
  type        = bool
  default     = false
}

# -----------------------
# SECURITY GROUP CONFIGURATION
# -----------------------

variable "application_security_group_id" {
  description = "Centrally managed EC2 security group ID."
  type        = string
}

# -----------------------
# SSH CONFIGURATION
# -----------------------

variable "key_name" {
  description = "EC2 key pair name for SSH access."
  type        = string
  default     = null
}

# -----------------------
# AMI CONFIGURATION
# -----------------------

variable "ec2_ami_id" {
  description = "EC2 AMI ID."
  type        = string
}

# -----------------------
# EC2 INSTANCE CONFIGURATION
# -----------------------

variable "ec2_instance_type" {
  description = "EC2 instance type."
  type        = string
  default     = "t3.micro"
}

variable "iam_instance_profile" {
  description = "EC2 IAM instance profile."
  type        = string
}

# -----------------------
# MONITORING CONFIGURATION
# -----------------------

variable "monitoring_enabled" {
  description = "Enable detailed CloudWatch monitoring."
  type        = bool
  default     = false
}

# -----------------------
# EBS STORAGE CONFIGURATION
# -----------------------

variable "root_volume_size" {
  description = "Root EBS volume size in GiB."
  type        = number
  default     = 20
}

variable "root_volume_type" {
  description = "Root EBS volume type."
  type        = string
  default     = "gp3"
}

variable "ebs_kms_key_id" {
  description = "Optional KMS key ID."
  type        = string
  default     = null
}

# -----------------------
# USER DATA CONFIGURATION
# -----------------------

variable "user_data" {
  description = "EC2 bootstrap script."
  type        = string
  default     = null
  sensitive   = true
}

# -----------------------
# COMMON TAGS
# -----------------------

variable "tags" {
  description = "Common resource tags."
  type        = map(string)
  default     = {}
}