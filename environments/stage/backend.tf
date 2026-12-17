
# # ---------------------------------------------
# # S3 REMOTE BACKEND CONFIGURATION - STAGING
# # ---------------------------------------------

# terraform {
#   backend "s3" {
#     bucket       = "aws-infra-tfstate-791703732154"
#     key          = "task-management/stage/terraform.tfstate"
#     region       = "ap-south-1"
#     encrypt      = true
#     use_lockfile = true
#   }
# }