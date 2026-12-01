# VPC Outputs
output "vpc_id" {
  description = "ID of the VPC."
  value       = module.vpc.vpc_id
}

output "public_subnet_ids" {
  description = "IDs of the public subnets."
  value       = module.vpc.public_subnet_ids
}

output "private_subnet_ids" {
  description = "IDs of the private subnets."
  value       = module.vpc.application_subnet_ids
}

output "igw_id" {
  description = "ID of the Internet Gateway."
  value       = module.vpc.igw_id
}




# IAM Outputs

output "iam_role_name" {
  description = "Name of the IAM role for S3 read access."
  value       = module.iam_security.role_name
}




# S3 Outputs
output "s3_bucket_name" {
  description = "Name of the secure S3 bucket."
  value       = module.secure_s3.bucket_name
}

output "s3_bucket_arn" {
  description = "ARN of the secure S3 bucket."
  value       = module.secure_s3.bucket_arn
}





# EC2 Outputs

output "ec2_instance_id" {
  description = "ID of the development EC2 instance."
  value       = module.ec2_engine.instance_id
}

output "ec2_private_ip" {
  description = "Private IPv4 address of the development EC2 instance."
  value       = module.ec2_engine.private_ip
}

output "ec2_security_group_id" {
  description = "ID of the security group attached to the EC2 instance."
  value       = module.ec2_engine.security_group_id
}




# ALB SECURITY GROUP

output "alb_security_group_id" {
  description = "Security group ID of the ALB"
  value       = module.alb.alb_security_group_id
}

# APPLICATION LOAD BALANCER

output "alb_id" {
  description = "Application Load Balancer ID"
  value       = module.alb.alb_id
}

output "alb_arn" {
  description = "Application Load Balancer ARN"
  value       = module.alb.alb_arn
}

output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = module.alb.alb_dns_name
}

# TARGET GROUP

output "target_group_arn" {
  description = "Application target group ARN"
  value       = module.alb.target_group_arn
}