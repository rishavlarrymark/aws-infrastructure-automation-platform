
# -------------------------------------
# SECRETS MODULE VARIABLES
# -------------------------------------

variable "name" {
  description = "Application and environment name prefix for the secret."
  type        = string
}

variable "kms_key_arn" {
  description = "Customer-managed KMS key ARN used to encrypt the secret."
  type        = string
}

variable "tags" {
  description = "Common tags applied to the Secrets Manager secret."
  type        = map(string)
  default     = {}
}