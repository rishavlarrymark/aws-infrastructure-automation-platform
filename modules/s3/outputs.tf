# S3 Bucket Outputs

output "bucket_name" {
  description = "Name of the S3 bucket."
  value       = aws_s3_bucket.application.bucket
}

output "bucket_id" {
  description = "ID of the S3 bucket."
  value       = aws_s3_bucket.application.id
}

output "bucket_arn" {
  description = "ARN of the S3 bucket."
  value       = aws_s3_bucket.application.arn
}


# S3 IAM Policy Output

output "read_only_policy_arn" {
  description = "IAM read-only policy ARN if enabled."
  value       = var.enable_iam ? aws_iam_policy.s3_read_only[0].arn : null
}