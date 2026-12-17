# -----------------------------------------
# AWS PROVIDER CONFIGURATION - STAGING
# -----------------------------------------

provider "aws" {

  # AWS REGION
  region = var.aws_region

  # DEFAULT RESOURCE TAGS
  default_tags {
    tags = local.common_tags
  }
}