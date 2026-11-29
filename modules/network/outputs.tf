output "vpc_id" {
  description = "ID of the VPC."
  value       = aws_vpc.this.id
}

output "vpc_cidr" {
  description = "IPv4 CIDR range of the VPC."
  value       = aws_vpc.this.cidr_block
}

output "public_subnet_ids" {
  description = "Public subnet IDs keyed by Availability Zone."
  value       = { for az, subnet in aws_subnet.public : az => subnet.id }
}

output "private_app_subnet_ids" {
  description = "Private application subnet IDs keyed by Availability Zone."
  value       = { for az, subnet in aws_subnet.private_app : az => subnet.id }
}

output "private_db_subnet_ids" {
  description = "Private database subnet IDs keyed by Availability Zone."
  value       = { for az, subnet in aws_subnet.private_db : az => subnet.id }
}

output "nat_gateway_ids" {
  description = "NAT Gateway IDs keyed by Availability Zone; empty when disabled."
  value       = { for az, nat in aws_nat_gateway.this : az => nat.id }
}

output "s3_gateway_endpoint_id" {
  description = "S3 Gateway endpoint ID, or null when disabled."
  value       = try(aws_vpc_endpoint.s3[0].id, null)
}

output "private_app_route_table_ids" {
  description = "Application private route table IDs keyed by Availability Zone."
  value       = { for az, table in aws_route_table.private_app : az => table.id }
}

output "private_db_route_table_ids" {
  description = "Database private route table IDs keyed by Availability Zone."
  value       = { for az, table in aws_route_table.private_db : az => table.id }
}
