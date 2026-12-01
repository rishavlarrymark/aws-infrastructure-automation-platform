# IAM Role Outputs

output "role_name" {
  description = "IAM application role name."
  value       = aws_iam_role.application.name
}

output "role_arn" {
  description = "IAM application role ARN."
  value       = aws_iam_role.application.arn
}


# IAM Permissions Policy Output

output "policy_arn" {
  description = "IAM application permissions policy ARN."
  value       = aws_iam_policy.permissions.arn
}


# IAM Instance Profile Outputs

output "instance_profile_name" {
  description = "IAM instance profile name for EC2."
  value       = aws_iam_instance_profile.application.name
}

output "instance_profile_arn" {
  description = "IAM instance profile ARN for EC2."
  value       = aws_iam_instance_profile.application.arn
}


# S3 Permissions Policy Output

output "s3_policy_arn" {
  description = "IAM S3 access policy ARN."
  value       = aws_iam_policy.application_s3.arn
}