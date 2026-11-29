variable "aws_region" {
  description = "AWS region where the Terraform state bucket is created."
  type        = string
}

variable "state_bucket_name" {
  description = "Globally unique S3 bucket name dedicated to Terraform state."
  type        = string

  validation {
    condition     = length(var.state_bucket_name) >= 3 && length(var.state_bucket_name) <= 63
    error_message = "The S3 bucket name must be between 3 and 63 characters."
  }
}

variable "state_lock_table_name" {
  description = "DynamoDB table name used by Terraform 1.9.x for S3 backend state locking."
  type        = string

  validation {
    condition     = length(var.state_lock_table_name) >= 3 && length(var.state_lock_table_name) <= 255
    error_message = "The DynamoDB table name must be between 3 and 255 characters."
  }
}

variable "tags" {
  description = "Tags applied to the state bucket."
  type        = map(string)
  default = {
    ManagedBy   = "Terraform"
    Project     = "aws-infrastructure-master"
    Purpose     = "terraform-state"
    Environment = "shared"
  }
}
