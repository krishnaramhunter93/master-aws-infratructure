module "network" {
  source = "../../modules/network"

  name     = var.name
  vpc_cidr = var.vpc_cidr

  public_subnet_cidrs = var.public_subnet_cidrs

  private_app_subnet_cidrs = var.private_app_subnet_cidrs

  private_db_subnet_cidrs = var.private_db_subnet_cidrs

  enable_nat_gateway         = var.enable_nat_gateway
  enable_s3_gateway_endpoint = true

  tags = {
    Environment = "dev"
    Project     = "networking-foundation"
  }
}
