
# COMMON RESOURCE TAGS

locals {
  common_tags = {
    Project       = "AWS-Infrastructure-Automation-Platform"
    Application   = "Task-Management-Web-Application"
    Environment   = "dev"
    Owner         = "Rishav-Kumar-Giri"
    CostCenter    = "Cloud-Engineering"
    CloudProvider = "AWS"
    ManagedBy     = "Terraform"
  }
}