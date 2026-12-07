
# -----------------------------------------
# AWS PROVIDER CONFIGURATION - PRODUCTION
# -----------------------------------------

provider "aws" {

  # AWS REGION
  region = var.aws_region

  # AWS ACCOUNT RESTRICTION
  allowed_account_ids = [var.aws_account_id]

  # DEFAULT RESOURCE TAGS
  default_tags {
    tags = local.common_tags
  }
}