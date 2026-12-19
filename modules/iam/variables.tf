# IAM ROLE CONFIGURATION

variable "role_name" {
  description = "IAM role name"
  type        = string
}

variable "service_principal" {
  description = "AWS service that can assume this role"
  type        = string
}


# IAM PERMISSIONS CONFIGURATION

variable "policy_actions" {
  description = "Allowed IAM actions (least privilege)"
  type        = list(string)

  validation {
    condition     = length(var.policy_actions) > 0
    error_message = "At least one IAM action is required."
  }
}

variable "policy_resources" {
  description = "Resources the policy applies to"
  type        = list(string)
}


# S3 ACCESS CONFIGURATION

variable "s3_bucket_arn" {
  description = "ARN of the application S3 bucket"
  type        = string
}


# SECRETS MANAGER CONFIGURATION VARIABLES

variable "application_db_secret_arn" {
  type        = string
  description = "ARN of the application database secret."
}

variable "secrets_kms_key_arn" {
  type        = string
  description = "KMS key ARN used to encrypt the application secret."
}

variable "aws_region" {
  description = "AWS region where the application secret and KMS key are located."
  type        = string
}


# COMMON TAGS

variable "tags" {
  description = "Mandatory cost and ownership tags"
  type        = map(string)
}