# Project 01: AWS Networking Foundation

## Overview and requirements

Build a reusable VPC module for later application projects. It provides
network-level separation for internet-facing load balancers, application
workloads, and databases without creating compute or database services.

### Functional requirements

- One VPC with DNS support and hostnames.
- Public, private application, and private database subnets in two or more AZs.
- Public subnet routes use an Internet Gateway.
- Private subnets have no internet route by default; optional NAT egress is
  added only to application subnets.
- Optional high-availability NAT egress creates one NAT Gateway per AZ.
- Optional-free-by-default S3 gateway endpoint is enabled for all subnet route
  tables.
- Export VPC, subnet, NAT and route table IDs for later projects.

### Non-functional requirements

- Stable `for_each` resource addressing, explicit CIDRs and AZs.
- Environment-specific remote state with encryption, versioning, and locking.
- No public application ingress, AWS credentials, or secret values in source.
- Explicit review of cost and deployment plans; no automatic apply/destroy.

## Architecture

The network diagram and design rationale are in
[docs/roadmap.md](../../docs/roadmap.md). Workloads should be added in later
projects with security groups restricted to required sources and ports. No
application, database, NACL policy, DNS, peering, Transit Gateway, or
PrivateLink service is created here.

## Files and Terraform concepts

- `modules/network/`: reusable module, inputs, outputs, example, and mock tests.
- `environments/dev/`: root module composition, AWS provider, backend, and
  environment-specific CIDRs.
- `bootstrap/state-backend/`: versioned and encrypted state bucket.
- `for_each` keys resources by AZ for stable identity; a dynamic `route` block
  adds private default routes only when NAT is enabled.
- Resource references infer dependencies; explicit `depends_on` ensures the
  Internet Gateway exists before NAT creation.
- `try` returns a null endpoint output only when the optional endpoint is
  disabled; it does not hide provider or creation errors.

## Cost model and cost controls

Costs depend on region, traffic, and time. The default configuration creates no
NAT or interface endpoints. An S3 gateway endpoint has no hourly endpoint
charge. The state bucket incurs storage/request charges; the on-demand
DynamoDB lock table incurs charges for lock requests.

Indicative examples (verify in AWS Pricing Calculator; prices can change):

- NAT Gateway: commonly about USD 0.045/hour per gateway in US regions, roughly
  USD 33/month each at 730 hours, plus per-GB processing, transfer and public
  IPv4 charges. Two-AZ HA NAT therefore commonly starts around USD 66/month.
- Public IPv4 addresses, including NAT EIPs while allocated, may incur hourly
  charges.
- CloudWatch flow logs, interface endpoints, load balancers and compute are
  not enabled by this project and can increase costs substantially.

Set an AWS Budget and billing alert first. Keep `enable_nat_gateway = false`
unless private subnets need general internet egress. Prefer VPC endpoints for
AWS services where appropriate and cost-effective.

## Implementation steps

1. Install Terraform 1.9.8+, AWS CLI v2, and Git. Choose a region and confirm
   that at least two AZs and the desired services are available.
2. Configure temporary credentials and verify the identity:

   ```powershell
   aws sts get-caller-identity
   ```

3. Bootstrap the backend in [bootstrap/state-backend](../../bootstrap/state-backend).
   Review its plan; apply only after explicit approval.
4. Copy `environments/dev/backend.hcl.example` to `backend.hcl`; set `bucket`,
   `dynamodb_table`, and `region` to the corresponding bootstrap outputs. Keep
   this ignored local file out of Git.
5. Initialize and validate from `environments/dev`:

   ```powershell
   terraform init -backend-config=backend.hcl
   terraform fmt -check -recursive
   terraform validate
   terraform plan -out=tfplan
   ```

6. Review the AWS account, region, CIDRs, subnet/AZ layout, endpoint routes,
   backend key, and cost implications. If enabling NAT, account for one
   gateway per configured AZ.
7. Only after explicit human approval, apply the exact reviewed plan:

   ```powershell
   terraform apply tfplan
   ```

The saved plan may contain sensitive values; do not share or commit it.

## Validation and tests

From `modules/network`, with Terraform 1.9.8+:

```powershell
terraform init -backend=false
terraform fmt -check -recursive
terraform validate
terraform test
```

The native Terraform tests mock the AWS provider and cover multi-AZ subnet
counts, default-disabled NAT, and invalid VPC CIDR rejection. These tests are
not an AWS deployment. A future security scanning stage should include
Terraform static checks and policy review before plan approval.

## Security

- State bucket blocks public access, uses versioning and SSE-S3. Restrict its
  IAM access; migrate bootstrap state securely.
- Use temporary credentials, not static keys. The GitHub OIDC role is planned
  with Project 08.
- Databases are in private subnets; no inbound rules are provisioned. Security
  groups and route policy must be defined by consuming projects.
- CIDRs are examples; check for overlap with corporate networks, peering, VPNs,
  and future environments before use.

## Troubleshooting

- **AZ not found:** choose AZs available to the account/region; AZ names can map
  differently across accounts. Review current `DescribeAvailabilityZones`
  results and update all three CIDR maps consistently.
- **Overlapping subnet CIDR:** allocate distinct ranges contained in the VPC.
- **No internet egress from private subnet:** this is intentional by default.
  Enable NAT only after reviewing cost, or add narrowly scoped service
  endpoints in a later project.
- **Backend bucket missing:** complete bootstrap first and ensure the backend
  config uses its exact output and region.
- **State lock present:** confirm no Terraform process is active before
  considering lock recovery; do not force-unlock another operator's state.

## Disaster recovery

S3 versioning retains state object versions. Limit bucket and state access,
monitor changes, and document a recovery operator. Back up bootstrap state
securely. This starter does not configure cross-region bucket replication;
add it with an explicit recovery-point/recovery-time objective and cost review
before production use.

## Cleanup

1. Inspect AWS resources and state outputs. Remove any later workloads first.
2. From `environments/dev`, create and review a destroy plan:

   ```powershell
   terraform plan -destroy -out=destroy.tfplan
   ```

3. Only after explicit approval, run `terraform apply destroy.tfplan`.
4. Confirm NAT gateways, EIPs, endpoints, subnets, routes, IGW and VPC are gone.
5. Keep the state backend bucket and its versions; the bootstrap resource has
   deletion protection. Delete it only through a separately reviewed retention
   and recovery process after dependent state is migrated.

## Interview review

1. **Why do app and database tiers use private subnets?** They have no direct
   route from the internet; access is controlled through explicit workload
   security groups and intended network paths.
2. **Why use one NAT Gateway per AZ?** It avoids cross-AZ dependency and
   improves availability, at higher hourly cost. A single NAT is cheaper but a
   single-AZ failure/outage affects all private egress.
3. **Are security groups and NACLs equivalent?** No. Security groups are
   stateful and attached to ENIs; NACLs are stateless subnet filters. Security
   groups are the primary workload control here.
4. **How is the S3 backend locked with Terraform 1.9.8?** A DynamoDB table
   serializes state operations. Newer Terraform versions support native S3
   lockfiles; migrate deliberately before changing locking methods.
5. **Why not workspaces for dev and prod?** Workspaces separate state names but
   do not establish account, permission, or blast-radius isolation.
6. **Why `for_each` keyed by AZ?** Stable logical keys avoid index shifts when
   subnet entries are added or removed.

## Portfolio summary

**Title:** Multi-AZ AWS Network Foundation with Terraform

**Description:** Designed a reusable Terraform VPC module with public,
application-private, and database-private subnet tiers; optional per-AZ NAT
egress; S3 gateway endpoint routing; and an encrypted, versioned S3 state
backend using DynamoDB state locking for Terraform 1.9.8.

**Resume bullets (claim only what you personally validate/deploy):**

- Built a reusable Terraform module for multi-AZ AWS network segmentation with
  stable AZ-keyed resources and environment-specific configuration.
- Implemented encrypted/versioned remote Terraform state with DynamoDB locking,
  and cost-gated private egress.
- Added native Terraform mock-provider tests and documented security, cost,
  recovery, and cleanup workflows.

## Completion checklist

- [ ] Confirm two or more AZs and non-overlapping CIDRs.
- [ ] Bootstrap a protected S3 state bucket and securely retain its state.
- [ ] Run fmt, validate, and module tests on Terraform 1.9.8+.
- [ ] Review plan, cost, identity, region, and explicit apply approval.
- [ ] If deployed, verify resources and record actual validation in
  `MASTER_PROGRESS.md`.
- [ ] Run reviewed cleanup when the learning exercise is complete.
