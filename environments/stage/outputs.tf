# -----------------------
# ENVIRONMENT OUTPUTS
# -----------------------

output "environment" {
  description = "Deployment environment."
  value       = var.environment
}

output "aws_region" {
  description = "AWS deployment region."
  value       = var.aws_region
}




# ---------------------
# VPC NETWORK OUTPUTS
# ---------------------

output "vpc_id" {
  description = "ID of the application VPC."
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "IDs of public subnets."
  value       = module.vpc.public_subnet_ids
}

output "application_subnet_ids" {
  description = "IDs of private application subnets."
  value       = module.vpc.application_subnet_ids
}

output "database_subnet_ids" {
  description = "IDs of private database subnets."
  value       = module.vpc.database_subnet_ids
}




# --------------------
# S3 STORAGE OUTPUTS
# --------------------

output "s3_bucket_arn" {
  description = "ARN of the application S3 bucket."
  value       = module.secure_s3.bucket_arn
}




# ---------------------
# IAM SECURITY OUTPUTS
# ---------------------

output "iam_instance_profile_name" {
  description = "Name of the EC2 IAM instance profile."
  value       = module.iam_security.instance_profile_name
}




# ----------------------------
# EC2 SECURITY GROUP OUTPUTS
# ----------------------------

output "ec2_security_group_id" {
  description = "Application EC2 security group ID."
  value       = aws_security_group.ec2_sg.id
}



# ----------------------
# RDS DATABASE OUTPUTS
# ----------------------

output "rds_security_group_id" {
  description = "ID of the RDS security group."
  value       = aws_security_group.rds_sg.id
}



# ------------------------------------
# APPLICATION LOAD BALANCER OUTPUTS
# ------------------------------------

output "alb_security_group_id" {
  description = "Security group ID of the Application Load Balancer."
  value       = aws_security_group.alb_sg.id
}

output "alb_target_group_arn" {
  description = "ARN of the application target group."
  value       = module.alb.target_group_arn
}



# ---------------------
# AUTO SCALING OUTPUTS
# ---------------------

output "asg_name" {
  description = "Name of the application Auto Scaling Group."
  value       = module.asg.name
}