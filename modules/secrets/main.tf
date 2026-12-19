
# -------------------------------------
# APPLICATION DATABASE SECRET
# -------------------------------------

resource "aws_secretsmanager_secret" "application_db" {
  name        = "${var.name}/database/application"
  description = "Stores FastAPI application PostgreSQL credentials."

  kms_key_id              = var.kms_key_arn
  recovery_window_in_days = 30

  tags = var.tags
}