# -------------------------------
# VPC NETWORK FOUNDATION LAYER
# -------------------------------

# CREATE VPC AND MULTI-AZ SUBNETS

module "vpc" {
  source = "../../modules/vpc"

  name                = var.vpc_name
  vpc_cidr_block      = var.vpc_cidr_block
  availability_zones  = var.availability_zones
  public_subnet_cidrs = var.public_subnet_cidrs
  app_subnet_cidrs    = var.app_subnet_cidrs
  db_subnet_cidrs     = var.db_subnet_cidrs

  tags = local.common_tags
}




# ---------------------------------
# S3 STORAGE CONFIGURATION
# ---------------------------------

# CREATE APPLICATION STORAGE BUCKET

module "secure_s3" {
  source = "../../modules/s3"

  bucket_name = var.s3_bucket_name

  noncurrent_version_expiration_days = var.s3_noncurrent_version_expiration_days

  enable_iam = false

  tags = local.common_tags
}




# --------------------------------
# IAM SECURITY CONFIGURATION
# --------------------------------

# RETRIEVE CURRENT AWS ACCOUNT ID

data "aws_caller_identity" "current" {}

# CONSTRUCT ECR REPOSITORY ARN
locals {
  ecr_repository_arn = "arn:aws:ecr:${var.aws_region}:${data.aws_caller_identity.current.account_id}:repository/${var.ecr_repository_name}"
}

# CREATE APPLICATION IAM ROLE AND PERMISSIONS
module "iam_security" {
  source = "../../modules/iam"

  role_name         = var.iam_role_name
  service_principal = var.iam_service_principal

  policy_actions = var.iam_policy_actions

  policy_resources = [
    local.ecr_repository_arn
  ]

  s3_bucket_arn = module.secure_s3.bucket_arn

  tags = local.common_tags
}




# -----------------------------
# EC2 COMPUTE CONFIGURATION
# -----------------------------

# CREATE PRIVATE APPLICATION EC2 INSTANCE

module "ec2_engine" {
  source = "../../modules/ec2"

  # IDENTIFICATION AND NETWORKING
  name      = var.ec2_name
  vpc_id    = module.vpc.vpc_id
  subnet_id = module.vpc.application_subnet_ids[0]

  # SECURITY GRPOUP IDs
  alb_security_group_id = module.alb.alb_security_group_id
  rds_security_group_id = module.rds.rds_security_group_id

  # ALB INGRESS CONFIGURATION
  enable_alb_ingress = true

  # COMPUTE CONFIGURATION
  ec2_ami_id        = var.ec2_ami_id
  ec2_instance_type = var.ec2_instance_type

  # IAM INSTANCE PROFILE
  iam_instance_profile = module.iam_security.instance_profile_name

  # APPLICATION NETWORK CONFIGURATION
  application_port = var.application_port

  # SSH SECURITY CONFIGURATION
  ssh_allowed_cidrs = var.ssh_allowed_cidrs
  key_name          = var.key_name

  # MONITORING AND STORAGE
  monitoring_enabled = var.monitoring_enabled
  root_volume_size   = var.root_volume_size
  root_volume_type   = var.root_volume_type
  ebs_kms_key_id     = var.ebs_kms_key_id

  # APPLICATION BOOTSTRAP CONFIGURATION
  user_data = templatefile(
    "${path.root}/../../modules/ec2/user_data.sh",
    {
      aws_region       = var.aws_region
      ecr_registry     = var.ecr_registry
      image_name       = var.image_name
      image_tag        = var.image_tag
      application_port = var.application_port
    }
  )

  # COMMON RESOURCE TAGS
  tags = local.common_tags
}




# -------------------------------
# RDS DATABASE CONFIGURATION
# -------------------------------

# CREATE PRIVATE POSTGRESQL DATABASE

module "rds" {
  source = "../../modules/rds"

  # DATABASE IDENTIFICATION
  name     = var.rds_name
  rds_name = var.rds_name

  # EXISTING VPC INFRASTRUCTURE
  vpc_id              = module.vpc.vpc_id
  database_subnet_ids = module.vpc.database_subnet_ids

  # APPLICATION EC2 SECURITY GROUP
  application_security_group_ids = [module.ec2_engine.security_group_id]

  # DATABASE CONFIGURATION
  rds_username       = var.rds_username
  rds_engine_version = var.rds_engine_version
  rds_instance_class = var.rds_instance_class

  # STORAGE CONFIGURATION
  rds_allocated_storage     = var.rds_allocated_storage
  rds_max_allocated_storage = var.rds_max_allocated_storage

  # AVAILABILITY AND BACKUP CONFIGURATION
  rds_backup_retention_period = var.rds_backup_retention_period
  rds_multi_az                = true

  # DELETION PROTECTION AND SNAPSHOT CONFIGURATION
  rds_deletion_protection       = true
  rds_skip_final_snapshot       = false
  rds_final_snapshot_identifier = "${var.rds_name}-final-snapshot"

  # COMMON RESOURCE TAGS
  tags = local.common_tags
}




# -------------------------------------------
# APPLICATION LOAD BALANCER CONFIGURATION.
# -------------------------------------------

# CREATE INTERNET-FACING APPLICATION LOAD BALANCER

module "alb" {
  source = "../../modules/alb"

  # IDENTIFICATION AND NETWORKING
  name              = var.alb_name
  vpc_id            = module.vpc.vpc_id
  public_subnet_ids = module.vpc.public_subnet_ids

  # TARGET SECURITY GROUP
  application_security_group_id = module.ec2_engine.security_group_id

  # HTTPS CERTIFICATE
  certificate_arn = var.certificate_arn

  # COMMON RESOURCE TAGS
  tags = local.common_tags
}

# ALB TO EC2 SECURITY GROUP RULE
# ALLOW HTTPS FROM ALB TO NGINX ON EC2

resource "aws_vpc_security_group_ingress_rule" "https_from_alb" {
  security_group_id            = module.ec2_engine.security_group_id
  referenced_security_group_id = module.alb.alb_security_group_id

  description = "Allow HTTPS traffic from ALB to Nginx on port 8443"

  ip_protocol = "tcp"
  from_port   = var.application_port
  to_port     = var.application_port
}




# ---------------------------------------
# AUTO SCALING GROUP CONFIGURATIONS
# ---------------------------------------

module "asg" {
  source = "../../modules/asg"

  # ASG IDENTIFICATION
  name = var.asg_name

  # LAUNCH TEMPLATE CONFIGURATION
  ami_id           = var.ec2_ami_id
  instance_type    = var.ec2_instance_type
  root_device_name = var.app_root_device_name

  # AUTO SCALING CAPACITY
  min_size         = var.asg_min_size
  desired_capacity = var.asg_desired_capacity
  max_size         = var.asg_max_size

  # Other infrastructure dependencies
  instance_profile_name  = module.iam_security.instance_profile_name
  security_group_id      = module.ec2_engine.security_group_id
  application_subnet_ids = module.vpc.application_subnet_ids
  target_group_arn       = module.alb.target_group_arn

  # HEALTH CHECK CONFIGURATION
  health_check_grace_period = var.asg_health_check_grace_period
  default_instance_warmup   = var.asg_instance_warmup

  tags = local.common_tags
}




# --------------------------------
# ALB TARGET GROUP ATTACHMENT
# --------------------------------

# # REGISTER APPLICATION EC2 INSTANCE WITH ALB TARGET GROUP
# resource "aws_lb_target_group_attachment" "application" {
#   target_group_arn = module.alb.target_group_arn
#   target_id        = module.ec2_engine.instance_id
#   port             = var.application_port
# }