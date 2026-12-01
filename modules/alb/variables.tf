# ALB IDENTIFICATION

variable "name" {
  description = "Name prefix used for ALB-related resources"
  type        = string
}

# NETWORK CONFIGURATION

variable "vpc_id" {
  description = "ID of the VPC"
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnet IDs across at least two Availability Zones"
  type        = list(string)

  validation {
    condition     = length(var.public_subnet_ids) >= 2
    error_message = "ALB requires at least two public subnets."
  }
}

# SECURITY GROUP CONFIGURATION

variable "application_security_group_id" {
  description = "Application EC2 security group ID"
  type        = string
}

# HTTPS CERTIFICATE CONFIGURATION

variable "certificate_arn" {
  description = "ACM certificate ARN for HTTPS listener"
  type        = string
}

# COMMON TAGS

variable "tags" {
  description = "Common tags applied to ALB resources"
  type        = map(string)
  default     = {}
}