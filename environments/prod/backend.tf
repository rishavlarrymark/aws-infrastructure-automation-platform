terraform {
  backend "s3" {
    bucket       = "your-terraform-state-bucket"
    key          = "task-management/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}