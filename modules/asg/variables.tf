
# -----------------------
# AUTOSCALING GROUP IDENTIFICATION
# -----------------------

variable "name" {
  description = "Name of the Auto Scaling Group."
  type        = string
}

# -----------------------
# EC2 LAUNCH TEMPLATE CONFIGURATION
# -----------------------

variable "ami_id" {
  description = "AMI ID for EC2 instances."
  type        = string
}

variable "instance_type" {
  description = "EC2 instance type."
  type        = string
}

variable "key_name" {
  description = "EC2 key pair name for SSH access."
  type        = string
  default     = null
}

variable "instance_profile_name" {
  description = "IAM instance profile attached to EC2 instances."
  type        = string
}

variable "security_group_id" {
  description = "Application EC2 security group ID."
  type        = string
}

variable "root_device_name" {
  description = "AMI root device name."
  type        = string
}

# APPLICATION BOOTSTRAP
variable "user_data" {
  description = "Bootstrap script executed when an EC2 instance launches."
  type        = string
  sensitive   = true
}


# -----------------------
# NETWORK CONFIGURATION
# -----------------------

variable "application_subnet_ids" {
  description = "Private subnet IDs across availability zones."
  type        = list(string)
}


# -----------------------
# LOAD BALANCER CONFIGURATION
# -----------------------

variable "target_group_arn" {
  description = "ALB target group ARN."
  type        = string
}


# -----------------------
# AUTO SCALING CAPACITY CONFIGURATION
# -----------------------

variable "min_size" {
  description = "Minimum number of EC2 instances."
  type        = number
  default     = 2
}

variable "desired_capacity" {
  description = "Desired number of EC2 instances."
  type        = number
  default     = 2
}

variable "max_size" {
  description = "Maximum number of EC2 instances."
  type        = number
  default     = 4
}


# -----------------------
# HEALTH CHECK CONFIGURATION
# -----------------------

variable "health_check_grace_period" {
  description = "Grace period for instance health checks."
  type        = number
  default     = 300
}

variable "default_instance_warmup" {
  description = "Instance warm-up duration."
  type        = number
  default     = 300
}

# -----------------------
# COMMON TAGS
# -----------------------

variable "tags" {
  description = "Common tags applied to ASG resources."
  type        = map(string)
  default     = {}
}
