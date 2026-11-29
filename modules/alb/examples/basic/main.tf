module "alb" {
  source = "../../"

  name              = "learning-web"
  vpc_id            = var.vpc_id
  vpc_cidr          = var.vpc_cidr
  public_subnet_ids = var.public_subnet_ids

  # Leave both values null until a real hostname and public hosted zone exist.
  domain_name     = null
  route53_zone_id = null

  tags = {
    Environment = "dev"
    Project     = "high-availability-web"
  }
}
