# -----------------------------------------
# AWS PROVIDER CONFIGURATION - LOCALSTACK
# -----------------------------------------

provider "aws" {

  # AWS REGION
  region = var.aws_region

  # LOCALSTACK CREDENTIALS
  access_key = "test"
  secret_key = "test"

  # LOCALSTACK VALIDATION SETTINGS
  skip_credentials_validation = true
  skip_metadata_api_check     = true
  skip_requesting_account_id  = true
  skip_region_validation      = true

  # S3 CONFIGURATION
  s3_use_path_style = true

  # LOCALSTACK SERVICE ENDPOINTS
  endpoints {
    ec2            = "http://127.0.0.1:4566"
    iam            = "http://127.0.0.1:4566"
    s3             = "http://127.0.0.1:4566"
    elb            = "http://127.0.0.1:4566"
    elbv2          = "http://127.0.0.1:4566"
    sts            = "http://127.0.0.1:4566"
    rds            = "http://127.0.0.1:4566"
    autoscaling    = "http://127.0.0.1:4566"
    secretsmanager = "http://127.0.0.1:4566"
    kms            = "http://127.0.0.1:4566"
    lambda         = "http://127.0.0.1:4566"
    sqs            = "http://127.0.0.1:4566"
    dynamodb       = "http://127.0.0.1:4566"
  }

  # DEFAULT RESOURCE TAGS
  default_tags {
    tags = local.common_tags
  }
}
