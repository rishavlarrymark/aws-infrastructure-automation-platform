
# ---------------------------------------------
# S3 REMOTE BACKEND CONFIGURATION - PRODUCTION
# ---------------------------------------------

terraform {
  backend "s3" {
    bucket       = "your-terraform-state-bucket"
    key          = "task-management/prod/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}