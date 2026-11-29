variable "name" {
  description = "Name for the ALB and related resources; must meet ALB naming restrictions."
  type        = string

  validation {
    condition     = can(regex("^[A-Za-z0-9][A-Za-z0-9-]{0,22}[A-Za-z0-9]$", var.name))
    error_message = "Name must be 2-24 characters, start and end with a letter or number, and contain only letters, numbers, or hyphens."
  }
}

variable "vpc_id" {
  description = "VPC ID containing the ALB and target group."
  type        = string
}

variable "vpc_cidr" {
  description = "VPC IPv4 CIDR used to restrict ALB egress to in-VPC targets."
  type        = string

  validation {
    condition     = can(cidrnetmask(var.vpc_cidr))
    error_message = "vpc_cidr must be a valid IPv4 CIDR range."
  }
}

variable "public_subnet_ids" {
  description = "Public subnet IDs in at least two Availability Zones."
  type        = list(string)

  validation {
    condition     = length(var.public_subnet_ids) >= 2
    error_message = "Provide at least two public subnet IDs."
  }
}

variable "domain_name" {
  description = "Optional DNS hostname for ACM HTTPS. Leave null until you own and configure the hostname."
  type        = string
  default     = null
  nullable    = true

  validation {
    condition     = var.domain_name == null || can(regex("^[A-Za-z0-9.-]+$", var.domain_name))
    error_message = "domain_name must be a DNS hostname without a scheme, path, or port."
  }
}

variable "route53_zone_id" {
  description = "ID of the public Route 53 hosted zone for domain_name; required to enable DNS validation and the alias record."
  type        = string
  default     = null
  nullable    = true
}

variable "target_port" {
  description = "HTTP port on registered application instances."
  type        = number
  default     = 80

  validation {
    condition     = var.target_port >= 1 && var.target_port <= 65535
    error_message = "target_port must be between 1 and 65535."
  }
}

variable "health_check_path" {
  description = "HTTP path used by the ALB target group health check."
  type        = string
  default     = "/"
}

variable "allowed_ingress_cidrs" {
  description = "IPv4 CIDRs allowed to reach the ALB listeners."
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "enable_deletion_protection" {
  description = "Protect the ALB from accidental deletion."
  type        = bool
  default     = false
}

variable "tags" {
  description = "Tags applied to ALB module resources."
  type        = map(string)
  default     = {}
}
