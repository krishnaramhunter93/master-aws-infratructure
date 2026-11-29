module "network" {
  source = "../../"

  name     = "learning-dev"
  vpc_cidr = "10.40.0.0/16"

  public_subnet_cidrs = {
    "us-east-1a" = "10.40.0.0/24"
    "us-east-1b" = "10.40.1.0/24"
  }

  private_app_subnet_cidrs = {
    "us-east-1a" = "10.40.10.0/24"
    "us-east-1b" = "10.40.11.0/24"
  }

  private_db_subnet_cidrs = {
    "us-east-1a" = "10.40.20.0/24"
    "us-east-1b" = "10.40.21.0/24"
  }

  enable_nat_gateway = false
  tags = {
    Environment = "dev"
    Project     = "networking-foundation"
  }
}
