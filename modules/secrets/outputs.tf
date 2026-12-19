# -------------------------------------
# APPLICATION DATABASE SECRET OUTPUT
# -------------------------------------

output "application_db_secret_arn" {
  description = "ARN of the application database secret for IAM permissions and application access."
  value       = aws_secretsmanager_secret.application_db.arn
}