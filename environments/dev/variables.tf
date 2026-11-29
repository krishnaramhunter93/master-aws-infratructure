variable "aws_region" {
  description = "AWS region for this environment."
  type        = string
  default     = "us-east-1"
}

variable "name" {
  description = "Prefix for project 01 resources."
  type        = string
  default     = "aws-master-dev"
}

variable "vpc_cidr" {
  description = "VPC CIDR range."
  type        = string
  default     = "10.40.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "Public subnet CIDRs keyed by AZ name."
  type        = map(string)
  default = {
    "us-east-1a" = "10.40.0.0/24"
    "us-east-1b" = "10.40.1.0/24"
  }
}

variable "private_app_subnet_cidrs" {
  description = "Private application subnet CIDRs keyed by AZ name."
  type        = map(string)
  default = {
    "us-east-1a" = "10.40.10.0/24"
    "us-east-1b" = "10.40.11.0/24"
  }
}

variable "private_db_subnet_cidrs" {
  description = "Private database subnet CIDRs keyed by AZ name."
  type        = map(string)
  default = {
    "us-east-1a" = "10.40.20.0/24"
    "us-east-1b" = "10.40.21.0/24"
  }
}

variable "enable_nat_gateway" {
  description = "Enable one billable NAT Gateway per AZ for private subnet egress."
  type        = bool
  default     = false
}
