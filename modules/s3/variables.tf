# S3 BUCKET CONFIGURATION

variable "bucket_name" {
  description = "S3 bucket name."
  type        = string
}


# IAM CONFIGURATION

variable "enable_iam" {
  description = "Whether to create an S3 read-only IAM policy."
  type        = bool
  default     = false
}


# LIFECYCLE CONFIGURATION

variable "noncurrent_version_expiration_days" {
  description = "Days before old object versions expire."
  type        = number
  default     = 90
}


# COMMON TAGS

variable "tags" {
  description = "Resource tags."
  type        = map(string)
}