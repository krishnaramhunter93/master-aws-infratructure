variable "name" {
  description = "Prefix used for resource names."
  type        = string

  validation {
    condition     = length(var.name) >= 1 && length(var.name) <= 32
    error_message = "Name must be between 1 and 32 characters."
  }
}

variable "vpc_cidr" {
  description = "IPv4 CIDR range for the VPC."
  type        = string

  validation {
    condition     = can(cidrnetmask(var.vpc_cidr))
    error_message = "vpc_cidr must be a valid IPv4 CIDR range."
  }
}

variable "public_subnet_cidrs" {
  description = "Public subnet CIDRs keyed by AWS Availability Zone name."
  type        = map(string)

  validation {
    condition     = alltrue([for cidr in values(var.public_subnet_cidrs) : can(cidrnetmask(cidr))])
    error_message = "Every public subnet CIDR must be valid."
  }
}

variable "private_app_subnet_cidrs" {
  description = "Private application subnet CIDRs keyed by AWS Availability Zone name."
  type        = map(string)

  validation {
    condition     = alltrue([for cidr in values(var.private_app_subnet_cidrs) : can(cidrnetmask(cidr))])
    error_message = "Every private application subnet CIDR must be valid."
  }
}

variable "private_db_subnet_cidrs" {
  description = "Private database subnet CIDRs keyed by AWS Availability Zone name."
  type        = map(string)

  validation {
    condition     = alltrue([for cidr in values(var.private_db_subnet_cidrs) : can(cidrnetmask(cidr))])
    error_message = "Every private database subnet CIDR must be valid."
  }
}

variable "enable_nat_gateway" {
  description = "Create one NAT Gateway per AZ and route application subnets through it. This adds ongoing cost."
  type        = bool
  default     = false
}

variable "enable_s3_gateway_endpoint" {
  description = "Create an S3 Gateway VPC endpoint and associate it with all subnet route tables."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags applied to module resources."
  type        = map(string)
  default     = {}
}
