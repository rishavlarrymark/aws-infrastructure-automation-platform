
# --------------------------------------------------
# AWS ACCOUNT IDENTITY
# --------------------------------------------------

data "aws_caller_identity" "current" {}


# --------------------------------------------------
# LOCAL CONFIGURATION
# --------------------------------------------------

# ECR Repository ARN
locals {
  ecr_repository_arn = "arn:aws:ecr:${var.aws_region}:${data.aws_caller_identity.current.account_id}:repository/${var.ecr_repository_name}"
}


# --------------------------------------------------
# VPC MODULE
# --------------------------------------------------

module "vpc" {
  source = "../../modules/vpc"

  # VPC Details
  name           = var.vpc_name
  vpc_cidr_block = var.vpc_cidr_block

  # Availability Zones & Subnets
  availability_zones  = var.availability_zones
  public_subnet_cidrs = var.public_subnet_cidrs
  app_subnet_cidrs    = var.app_subnet_cidrs
  db_subnet_cidrs     = var.db_subnet_cidrs

  # NAT Gateway
  enable_nat_gateway = var.enable_nat_gateway

  # Resource Tags
  tags = local.common_tags
}




# --------------------------------------------------
# S3 MODULE
# --------------------------------------------------

module "secure_s3" {
  source = "../../modules/s3"

  # S3 Bucket Configuration
  bucket_name                        = var.s3_bucket_name
  noncurrent_version_expiration_days = var.s3_noncurrent_version_expiration_days
  enable_iam                         = false

  # Resource Tags
  tags = local.common_tags
}




# --------------------------------------------------
# IAM MODULE
# --------------------------------------------------

module "iam_security" {
  source = "../../modules/iam"

  # IAM Role Configuration
  role_name         = var.iam_role_name
  service_principal = var.iam_service_principal

  # ECR Permissions
  policy_actions   = var.iam_policy_actions
  policy_resources = [local.ecr_repository_arn]

  # S3 Permissions
  s3_bucket_arn = module.secure_s3.bucket_arn

  # Secrets Manager & KMS Permissions
  application_db_secret_arn = module.secrets.application_db_secret_arn
  secrets_kms_key_arn       = module.kms.key_arn
  aws_region                = var.aws_region

  # Resource Tags
  tags = local.common_tags
}




# --------------------------------------------------
# RDS DATABASE MODULE
# --------------------------------------------------

module "rds" {
  source = "../../modules/rds"

  # Database Identity
  name        = var.rds_name
  rds_db_name = var.rds_db_name

  # Network Configuration
  database_subnet_ids        = module.vpc.database_subnet_ids
  database_security_group_id = aws_security_group.rds_sg.id

  # Database Credentials & Engine
  rds_username       = var.rds_username
  rds_engine_version = var.rds_engine_version
  rds_instance_class = var.rds_instance_class

  # Database Credentials Encryption
  secrets_kms_key_arn = module.kms.key_arn

  # Database Storage
  rds_allocated_storage     = var.rds_allocated_storage
  rds_max_allocated_storage = var.rds_max_allocated_storage

  # Backup Configuration
  rds_backup_retention_period = var.rds_backup_retention_period

  # Availability & Deletion Configuration
  rds_multi_az                  = var.rds_multi_az
  rds_deletion_protection       = var.rds_deletion_protection
  rds_skip_final_snapshot       = var.rds_skip_final_snapshot
  rds_final_snapshot_identifier = var.rds_final_snapshot_identifier

  # Resource Tags
  tags = local.common_tags
}




# --------------------------------------------------
# KMS MODULE
# --------------------------------------------------

module "kms" {
  source = "../../modules/kms"

  name = var.rds_name
  tags = local.common_tags
}




# --------------------------------------------------
# SECRETS MANAGER MODULE
# --------------------------------------------------

module "secrets" {
  source = "../../modules/secrets"

  name        = var.rds_name
  kms_key_arn = module.kms.key_arn

  tags = local.common_tags
}




# --------------------------------------------------
# APPLICATION LOAD BALANCER MODULE
# --------------------------------------------------

module "alb" {
  source = "../../modules/alb"

  # ALB Configuration
  name              = var.alb_name
  vpc_id            = module.vpc.vpc_id
  public_subnet_ids = module.vpc.public_subnet_ids

  # Security & Application Port
  alb_security_group_id = aws_security_group.alb_sg.id
  application_port      = var.application_port

  # Resource Tags
  tags = local.common_tags
}




# --------------------------------------------------
# APPLICATION BOOTSTRAP CONFIGURATION
# --------------------------------------------------

# User Data Template
locals {
  application_user_data = templatefile(
    "${path.root}/../../modules/ec2/user_data.sh",
    {
      aws_region       = var.aws_region
      ecr_registry     = var.ecr_registry
      image_name       = var.image_name
      image_tag        = var.image_tag
      application_port = var.application_port
    }
  )
}




# --------------------------------------------------
# AUTO SCALING GROUP MODULE
# --------------------------------------------------

module "asg" {
  source = "../../modules/asg"

  # Launch Template Configuration
  name             = var.asg_name
  ami_id           = var.ec2_ami_id
  instance_type    = var.ec2_instance_type
  key_name         = var.key_name
  root_device_name = var.app_root_device_name

  # IAM & Security Configuration
  instance_profile_name = module.iam_security.instance_profile_name
  security_group_id     = aws_security_group.ec2_sg.id

  # Network & Load Balancer Configuration
  application_subnet_ids = module.vpc.application_subnet_ids
  target_group_arn       = module.alb.target_group_arn

  # Auto Scaling Capacity
  min_size         = var.asg_min_size
  desired_capacity = var.asg_desired_capacity
  max_size         = var.asg_max_size

  # Health Check & Instance Warmup
  health_check_grace_period = var.asg_health_check_grace_period
  default_instance_warmup   = var.asg_instance_warmup

  # Application Bootstrap
  user_data = local.application_user_data

  # Resource Tags
  tags = local.common_tags
}