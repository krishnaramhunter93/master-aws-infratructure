# Network Module

Creates an IPv4 VPC with public, private application, and private database
subnets across at least two AZs. Public subnets route through an Internet
Gateway. Private route tables are isolated by default. When NAT is explicitly
enabled, one NAT Gateway is created per AZ and only application subnet routes
use it; database subnets remain without a default internet route. An S3 gateway
endpoint is enabled by default and associated with every route table.

The module does not create workload security groups, network ACL rules,
interface endpoints, flow logs, peering, Transit Gateway, DNS, or workloads.
Consumers own those decisions. Use dedicated security groups with minimal
protocol/port/source rules. The separate [ALB module](../alb/README.md) handles
application load balancing and optional ACM HTTPS certificates.

## Interface

See [variables.tf](variables.tf) and [outputs.tf](outputs.tf). CIDR maps must
share the same two or more AZ keys. CIDRs must not overlap and must fit within
the VPC CIDR; AWS validates overlap and containment during apply.

## Example

See [examples/basic](examples/basic) for a two-AZ configuration with NAT
disabled. The environment root in `environments/dev` is the canonical
composition example.

## Tests

Run `terraform test` from this module using Terraform 1.9.8+ and a downloaded AWS
provider. The tests use Terraform's mock AWS provider and do not deploy
resources.
