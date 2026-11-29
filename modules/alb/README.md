# Application Load Balancer Module

Creates an internet-facing ALB, an ALB security group, an HTTP target group,
and an HTTP listener. The target group is intentionally not populated; a later
Auto Scaling Group or application module should register healthy instances.
Until targets are registered, requests receive an ALB error response.

## HTTPS and certificates

HTTPS is optional and disabled by default because a real DNS name and public
Route 53 hosted zone are not available yet. To enable it, set both
`domain_name` and `route53_zone_id`. The module then requests an ACM public
certificate using DNS validation, creates the validation record, waits for ACM
validation, adds an HTTPS listener, redirects HTTP to HTTPS, and creates a
Route 53 ALIAS record for the hostname.

The hostname must be a domain you control and must be covered by the specified
public hosted zone. The AWS provider region must be the same region as the ALB;
the ACM certificate must also be in that region. Do not enter `http://`, a URL
path, or a port in `domain_name`.

If you use DNS outside Route 53, this module's automatic validation is not
suitable without changes: add the ACM CNAME records through that DNS provider,
wait for issuance, then supply the issued certificate ARN to an appropriate
listener configuration.

## Network and security

Use public subnets across at least two AZs and pass the VPC CIDR for scoped
target egress. The ALB accepts HTTP from
`allowed_ingress_cidrs`; when HTTPS is enabled it also accepts port 443 from
those CIDRs. In production, set ingress CIDRs according to the intended
audience and add IPv6 intentionally if required. The target instances must
allow the target port from `load_balancer_security_group_id`; do not open the
application port to the internet. ALB egress is limited to the configured
target port within the VPC CIDR.

The module does not create EC2 instances, an Auto Scaling Group, DNS domain
registration, or the hosted zone. It is the ALB/ACM building block for Project
02, not a complete web application deployment.

## Cost and lifecycle

ALBs incur hourly and capacity-unit charges while running, even before targets
are attached. ACM public certificates have no additional charge for use with
integrated AWS services such as ALB, but DNS and related AWS resources may have
charges. Check the current AWS Pricing Calculator before deployment. Deletion
protection is off by default for learning; enable it for environments where
accidental removal must be prevented.

## Tests

The Terraform native test checks the no-domain HTTP-only default and rejects a
domain configuration without a hosted-zone ID. Tests use a mocked AWS provider
and do not deploy resources.
