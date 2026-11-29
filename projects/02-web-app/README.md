# Project 02: Highly Available Web Application

## Current implementation status

The reusable ALB edge component is available in [modules/alb](../../modules/alb).
This does not yet complete Project 02: EC2 launch templates, Auto Scaling,
Route 53 domain setup, monitoring, and end-to-end deployment remain future work.

## ALB and HTTPS decision

Project 02 uses an internet-facing Application Load Balancer. TLS terminates at
the ALB's HTTPS listener, not in the VPC module. ACM public-certificate
provisioning is wired to Route 53 DNS validation in the ALB module.

There is no domain/hosted zone configured yet, so the module defaults to an
HTTP-only listener and does not request a certificate. Do not put a fake domain
into Terraform: ACM cannot issue a usable certificate until you control the
hostname and validation DNS record can be created. Once a public Route 53 zone
and hostname exist, set both `domain_name` and `route53_zone_id` in the module
call. The module will request/validate the certificate, attach it, redirect
HTTP to HTTPS, and add an ALIAS record.

## Cost and safety

An ALB is billable while running even if it has no targets. The module creates a
target group but no application servers; until Project 02 adds healthy targets,
requests will not serve a web app. Do not deploy it solely to test certificate
creation. Review the current regional ALB cost estimate before deployment.

## Planned completion

- [x] Define ALB listener and optional ACM/Route 53 integration.
- [ ] Add EC2 launch template and Auto Scaling Group in private application
  subnets.
- [ ] Attach the Auto Scaling Group to the ALB target group and verify health
  checks.
- [ ] Add hostname/hosted-zone variables after a real domain is available.
- [ ] Add monitoring, deployment, cost, recovery, and cleanup validation.
