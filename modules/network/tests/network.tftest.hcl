mock_provider "aws" {}

run "creates_multi_az_network_without_nat" {
  command = plan

  variables {
    name     = "test-network"
    vpc_cidr = "10.50.0.0/16"

    public_subnet_cidrs = {
      "us-east-1a" = "10.50.0.0/24"
      "us-east-1b" = "10.50.1.0/24"
    }

    private_app_subnet_cidrs = {
      "us-east-1a" = "10.50.10.0/24"
      "us-east-1b" = "10.50.11.0/24"
    }

    private_db_subnet_cidrs = {
      "us-east-1a" = "10.50.20.0/24"
      "us-east-1b" = "10.50.21.0/24"
    }

    enable_nat_gateway         = false
    enable_s3_gateway_endpoint = true
  }

  assert {
    condition     = aws_vpc.this.cidr_block == "10.50.0.0/16"
    error_message = "The VPC must use the configured CIDR."
  }

  assert {
    condition     = length(aws_subnet.public) == 2 && length(aws_subnet.private_app) == 2 && length(aws_subnet.private_db) == 2
    error_message = "Each subnet tier must span both configured AZs."
  }

  assert {
    condition     = length(aws_nat_gateway.this) == 0
    error_message = "NAT Gateways must remain absent when disabled."
  }
}

run "rejects_invalid_vpc_cidr" {
  command = plan

  variables {
    name     = "invalid-network"
    vpc_cidr = "not-a-cidr"

    public_subnet_cidrs = {
      "us-east-1a" = "10.60.0.0/24"
      "us-east-1b" = "10.60.1.0/24"
    }

    private_app_subnet_cidrs = {
      "us-east-1a" = "10.60.10.0/24"
      "us-east-1b" = "10.60.11.0/24"
    }

    private_db_subnet_cidrs = {
      "us-east-1a" = "10.60.20.0/24"
      "us-east-1b" = "10.60.21.0/24"
    }
  }

  expect_failures = [var.vpc_cidr]
}
