
# -----------------------
# ALB IDENTIFICATION
# -----------------------

variable "name" {
  description = "Name prefix for ALB resources."
  type        = string
}

# -----------------------
# NETWORK CONFIGURATION
# -----------------------

variable "vpc_id" {
  description = "VPC ID."
  type        = string
}

variable "public_subnet_ids" {
  description = "Public subnet IDs."
  type        = list(string)
}

# -----------------------
# SECURITY GROUP CONFIGURATION
# -----------------------

variable "alb_security_group_id" {
  description = "Centrally managed ALB security group ID."
  type        = string
}

# -----------------------
# APPLICATION CONFIGURATION
# -----------------------

variable "application_port" {
  description = "Application target port."
  type        = number
  default     = 8443
}

# -----------------------
# HTTPS CERTIFICATE CONFIGURATION
# -----------------------

# variable "certificate_arn" {
#   description = "ACM certificate ARN."
#   type        = string
# }

# -----------------------
# COMMON TAGS
# -----------------------

variable "tags" {
  description = "Common resource tags."
  type        = map(string)
  default     = {}
}
