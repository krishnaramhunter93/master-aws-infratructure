variable "vpc_id" {
  description = "Existing VPC ID."
  type        = string
}

variable "vpc_cidr" {
  description = "Existing VPC IPv4 CIDR."
  type        = string
}

variable "public_subnet_ids" {
  description = "Existing public subnet IDs in at least two Availability Zones."
  type        = list(string)
}
