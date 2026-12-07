
# -----------------------------------------------
# TERRAFORM AND PROVIDER VERSION CONFIGURATION
# -----------------------------------------------

terraform {
  required_version = ">= 1.17.3, < 2.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}