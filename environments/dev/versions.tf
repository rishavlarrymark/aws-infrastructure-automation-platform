# ============================================
# TERRAFORM AND PROVIDER VERSION CONFIGURATION
# ============================================

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}


# ================================
# AWS PROVIDER CONFIGURATION
# ================================

provider "aws" {
  region = var.aws_region
}