# ----------------
# KMS KEY ARN
# ----------------

output "key_arn" {
  description = "ARN of the application secrets KMS key"
  value       = aws_kms_key.application_secrets.arn
}


# --------------
# KMS KEY ID
# --------------

output "key_id" {
  description = "ID of the application secrets KMS key"
  value       = aws_kms_key.application_secrets.key_id
}