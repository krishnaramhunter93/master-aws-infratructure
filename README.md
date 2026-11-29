# AWS Infrastructure Master Project

A hands-on, staged portfolio for AWS architecture and Terraform. The repository
starts with a reusable, multi-AZ VPC and grows one project at a time; it does not
create cloud resources until you explicitly run `terraform apply`.

## Learning sequence

| # | Project | Main learning outcomes |
|---|---|---|
| 01 | [AWS Networking Foundation](projects/01-networking/README.md) | VPC, subnet tiers, routes, gateways, endpoints, Terraform modules, remote state |
| 02 | [Highly Available Web Application](projects/02-web-app/README.md) | ALB, EC2 Auto Scaling, TLS, DNS, health checks |
| 03 | Serverless File Processing | S3, Lambda, SQS/SNS, DynamoDB, API Gateway, retries and DLQs |
| 04 | Enterprise Database Infrastructure | RDS/Aurora PostgreSQL, Redis, backups, restore and DR |
| 05 | Containerized Microservices | Spring Boot, Docker, ECR, ECS/Fargate |
| 06 | Kubernetes Infrastructure | EKS, Helm, ingress, autoscaling, workload security |
| 07 | Event-Driven Microservices | MSK/Kafka, SQS, SNS, EventBridge, event contracts |
| 08 | CI/CD Automation | GitHub Actions OIDC, Terraform checks, build and deployment |
| 09 | Cloud Security Architecture | IAM, KMS, secrets, audit, detection and policy |
| 10 | Monitoring and Observability | CloudWatch, tracing, Prometheus, Grafana, SLOs |
| 11 | Multi-Account and Multi-Region | Account boundaries, centralized security, DR, provider aliases |
| 12 | Enterprise E-Commerce Capstone | React, Spring Boot services, Kafka, PostgreSQL, Redis, EKS |

The detailed sequence, dependencies, and scope boundaries are in
[MASTER_PROGRESS.md](MASTER_PROGRESS.md). Project 01 is implemented; Project
02 is in progress with an ALB module whose HTTPS path activates when a real
hostname and Route 53 hosted zone are configured. Other projects remain roadmap
items, not implied completed work.

## Architecture and cost

Project 01 creates one VPC with public, private application, and private database
subnets in at least two Availability Zones. Public subnets route to an Internet
Gateway. Private subnets have no internet route by default. An optional NAT
Gateway per AZ enables private outbound access; a free S3 gateway endpoint is
enabled by default. Application-specific security groups are left to consuming
projects rather than opening ports in a general-purpose network module.

Project 01's low-cost default has no NAT Gateways and no paid interface
endpoints. Expect no material hourly VPC charge, but the S3 state bucket,
on-demand DynamoDB state-lock requests, data transfer, and any enabled optional
resources can incur charges. NAT
Gateways also require public IPv4 addresses. Two NAT Gateways commonly add
roughly USD 65/month in fixed hourly charges in US regions, before data
processing and public IPv4 charges. Pricing is region- and date-dependent:
review the cost notes in
[Project 01](projects/01-networking/README.md) and use AWS Pricing Calculator
before deployment.

## Prerequisites

- AWS account with permission to create the resources in the selected project.
- AWS CLI v2; configure a named profile or use another temporary-credential
  method. Do not put access keys in Terraform files.
- Terraform **1.9.8 or newer**. For this Terraform version, the S3 backend uses
  a DynamoDB table for state locking.
- Git and a text editor. Project-specific language/container tools are listed
  when those projects are implemented.
- For CI, a GitHub OIDC identity provider and narrowly scoped AWS role (planned
  for Project 08); never use long-lived AWS keys in GitHub secrets.

## Deploy Project 01

These commands are for PowerShell and assume you start in the repository root.
They create the S3 state bucket, DynamoDB lock table, and VPC only when you
explicitly approve and run the `terraform apply` commands. Read the
[Project 01 guide](projects/01-networking/README.md) and [security policy](SECURITY.md)
first. Do not use production credentials.

### 1. Authenticate and confirm the target account

Use AWS IAM Identity Center or another temporary-credential workflow. For
Identity Center:

```powershell
aws configure sso --profile aws-learning
aws sso login --profile aws-learning
$env:AWS_PROFILE = "aws-learning"
$env:AWS_SDK_LOAD_CONFIG = "1"
$Region = "us-east-1"
$StateBucket = "aws-master-tfstate-REPLACE-WITH-UNIQUE-SUFFIX"
$LockTable = "aws-master-tfstate-lock-REPLACE-WITH-UNIQUE-SUFFIX"
aws sts get-caller-identity
```

Replace the bucket suffix with a globally unique, lowercase name. Confirm the
returned AWS account and user/role are the intended learning account. The
example network CIDRs use `us-east-1a` and `us-east-1b`; if you select another
region or different AZs, update all three subnet maps in
`environments/dev/variables.tf`. Ensure the CIDRs do not overlap your other
networks.

### 2. Run local module checks

These commands do not create AWS resources:

```powershell
Push-Location .\modules\network
terraform init -backend=false
terraform fmt -check -recursive
terraform validate
terraform test
Pop-Location

Push-Location .\modules\alb
terraform init -backend=false
terraform fmt -check -recursive
terraform validate
terraform test
Pop-Location
```

Terraform 1.9.8+ and a successful AWS provider download are required.

### 3. Bootstrap the remote-state bucket

The bootstrap's first Terraform state is local. Keep it private and securely
back it up; do not commit it. The bootstrap creates both the S3 state bucket
and the DynamoDB lock table required by the Terraform 1.9.8 backend.

```powershell
Push-Location .\bootstrap\state-backend
terraform init
terraform fmt -check
terraform validate
terraform plan -var="aws_region=$Region" -var="state_bucket_name=$StateBucket" -var="state_lock_table_name=$LockTable" -out=tfplan
```

Read the complete plan and verify the account, region, unique bucket name,
encryption, versioning, and public-access blocking. **Only after you approve
this exact plan**, create the bucket:

```powershell
terraform apply tfplan
$StateBucket = terraform output -raw state_bucket_name
$LockTable = terraform output -raw state_lock_table_name
$StateRegion = terraform output -raw state_bucket_region
Pop-Location
$Region = $StateRegion

$BackendHcl = @"
bucket         = "$StateBucket"
key            = "networking/dev/terraform.tfstate"
region         = "$StateRegion"
dynamodb_table = "$LockTable"
encrypt        = true
profile        = "$env:AWS_PROFILE"
"@
Set-Content -Path .\environments\dev\backend.hcl -Value $BackendHcl -Encoding ascii
```

### 4. Configure and initialize the dev backend

The preceding step writes the actual bootstrap outputs to the ignored local
`environments/dev/backend.hcl`, so Terraform does not prompt for backend
settings. Keep this file out of Git. Then initialize and review the plan:

```powershell
Push-Location .\environments\dev
terraform init -backend-config=backend.hcl
terraform fmt -check
terraform validate
terraform plan -var="aws_region=$Region" -out=tfplan
```

Confirm the plan targets the same AWS account and region, creates the intended
VPC/subnets/routes and S3 endpoint, and creates **no NAT Gateway** by default.
Review the CIDRs, AZ names, resource changes, and current AWS Pricing Calculator
estimate. The saved plan can contain sensitive data; do not share or commit it.

**Only after you approve the reviewed plan**, deploy it:

```powershell
terraform apply tfplan
```

### 5. Verify the deployment

Check Terraform outputs and confirm the VPC is available in AWS:

```powershell
terraform output
$VpcId = terraform output -raw vpc_id
aws ec2 describe-vpcs --vpc-ids $VpcId --query "Vpcs[0].{VpcId:VpcId,CidrBlock:CidrBlock,State:State}"
Pop-Location
```

Record actual validation and any deviations in
[MASTER_PROGRESS.md](MASTER_PROGRESS.md). No apply or destroy is run by this
README or the CI workflow. For cleanup, review the destroy procedure in the
[Project 01 guide](projects/01-networking/README.md); the state bucket is
separate and is not removed when the VPC is destroyed.

No apply or destroy is run by this repository's setup instructions or CI.

## Repository map

```text
bootstrap/                 S3 state backend foundation (local bootstrap state)
modules/network/           Reusable multi-AZ VPC module
modules/alb/               Reusable ALB with optional ACM/Route 53 HTTPS
environments/{dev,test,staging,prod}/
projects/                  Project specifications and implementation guides
applications/              Reserved for application source
kubernetes/ helm/           Reserved for container platform projects
scripts/ tests/             Automation and validation
docs/ diagrams/             Architecture, operations and design documentation
.github/workflows/          Non-deploying Terraform checks
```

The planned directory layout is expanded in [docs/roadmap.md](docs/roadmap.md).
Environment directories other than `dev` are intentionally scaffolded as
guidance only; production resources are not provisioned by this starter.

## Engineering principles

- Small modules with explicit inputs/outputs; separate reusable infrastructure
  from environment configuration.
- Separate state per environment and least-privilege AWS roles.
- Encryption, private data tiers, explicit cost review, and no committed state.
- `terraform plan` is reviewable; `apply` and `destroy` are always operator
  decisions, not automatic CI side effects.
- Architecture decisions and validation evidence are tracked in
  [MASTER_PROGRESS.md](MASTER_PROGRESS.md).

## License and contribution

See [CONTRIBUTING.md](CONTRIBUTING.md) and [SECURITY.md](SECURITY.md).
This learning project provides examples, not a guarantee of production
suitability. Review AWS service quotas, organizational policies, threat models,
pricing, and compliance requirements before reuse.
