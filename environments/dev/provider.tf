provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = "aws-infrastructure-master"
      Environment = "dev"
      ManagedBy   = "Terraform"
    }
  }
}
