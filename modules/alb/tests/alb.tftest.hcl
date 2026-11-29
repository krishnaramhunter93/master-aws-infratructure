mock_provider "aws" {}

run "http_only_when_domain_is_not_configured" {
  command = plan

  variables {
    name              = "test-web"
    vpc_id            = "vpc-0123456789abcdef0"
    vpc_cidr          = "10.70.0.0/16"
    public_subnet_ids = ["subnet-0123456789abcdef0", "subnet-0123456789abcdef1"]
  }

  assert {
    condition     = length(aws_acm_certificate.this) == 0
    error_message = "No ACM certificate should be requested without a hostname."
  }

  assert {
    condition     = length(aws_lb_listener.https) == 0
    error_message = "The HTTPS listener should remain disabled until a hostname is configured."
  }
}

run "requires_zone_for_domain" {
  command = plan

  variables {
    name              = "test-web"
    vpc_id            = "vpc-0123456789abcdef0"
    vpc_cidr          = "10.70.0.0/16"
    public_subnet_ids = ["subnet-0123456789abcdef0", "subnet-0123456789abcdef1"]
    domain_name       = "app.example.com"
  }

  expect_failures = [aws_lb.this]
}
