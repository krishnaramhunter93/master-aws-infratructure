output "state_bucket_name" {
  description = "S3 bucket name to configure as the Terraform backend."
  value       = aws_s3_bucket.terraform_state.id
}

output "state_bucket_region" {
  description = "AWS region containing the Terraform state bucket."
  value       = var.aws_region
}

output "state_lock_table_name" {
  description = "DynamoDB table name used for S3 backend state locking."
  value       = aws_dynamodb_table.terraform_state_lock.name
}
