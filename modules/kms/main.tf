# -----------------------
# KMS ENCRYPTION KEY
# -----------------------

resource "aws_kms_key" "application_secrets" {
  description             = "KMS key for application Secrets Manager secrets"
  enable_key_rotation     = true
  deletion_window_in_days = 30

  tags = var.tags
}


# -------------------
# KMS KEY ALIAS
# ------------------

resource "aws_kms_alias" "application_secrets" {
  name          = "alias/${var.name}-secrets"
  target_key_id = aws_kms_key.application_secrets.key_id
}