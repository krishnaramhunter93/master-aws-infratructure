terraform {
  required_version = ">= 1.9.8"

  backend "s3" {
    key     = "networking/dev/terraform.tfstate"
    region  = "us-east-1"
    encrypt = true
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}
