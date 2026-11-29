# Master Project Progress

Last updated: 2026-11-29

## Status

| Project | Status | Notes |
|---|---|---|
| Repository foundation | Complete | Roadmap, architecture principles, state bootstrap, CI checks |
| 01 - AWS Networking Foundation | Implemented; validation pending | Multi-AZ VPC module and dev environment; deployment not performed |
| 02 - Highly Available Web Application | In progress | ALB module supports optional ACM DNS validation/HTTPS; app targets and domain not configured |
| 03 - Serverless Architecture | Pending | S3, Lambda, SQS, SNS, DynamoDB, API Gateway |
| 04 - Enterprise Database Infrastructure | Pending | PostgreSQL, Aurora, Redis, backups and recovery |
| 05 - Containerized Microservices | Pending | Spring Boot, Docker, ECR, ECS/Fargate |
| 06 - Kubernetes Infrastructure | Pending | EKS, Helm, ingress, scaling and observability |
| 07 - Event-Driven Microservices | Pending | MSK/Kafka, SQS, SNS, EventBridge |
| 08 - CI/CD Automation | Pending | OIDC, validation, build, deployment strategies |
| 09 - Cloud Security Architecture | Pending | Least privilege, encryption, audit and detection |
| 10 - Monitoring and Observability | Pending | Logs, traces, metrics, dashboards and alerts |
| 11 - Multi-Account and Multi-Region | Pending | Account isolation and recovery |
| 12 - Enterprise Capstone | Pending | E-commerce services and end-to-end delivery |

## Architecture decisions

1. Terraform 1.9.8 is the baseline to match the available local CLI. The S3
   backend uses a PAY_PER_REQUEST DynamoDB table for state locking; migrate
   deliberately to native S3 lockfiles if upgrading the backend configuration
   to a Terraform version that supports them.
2. One state file per environment and project; workspaces are not used as a
   substitute for separate accounts, permissions, or production isolation.
3. Project 01 accepts subnet CIDRs keyed by Availability Zone so topology is
   explicit and stable. The module requires at least two AZs.
4. NAT Gateways are disabled by default; enabling them creates one per AZ for
   availability and predictable fault isolation. Budget for them before use.
5. The S3 gateway endpoint is enabled by default because it has no hourly
   endpoint charge. Interface endpoints and flow logs remain opt-in future work.
6. Application security groups are not created by the base VPC module.
   Consuming projects define narrowly scoped ingress and egress.
7. Bootstrap state starts local to avoid a circular dependency. Secure and
   migrate it to the created bucket when ready; never commit it.

## Known limitations

- This repository has not been applied to AWS. Account permissions, quotas,
  region/AZ support, actual costs, and deployment behavior remain unverified.
- The default VPC route tables/network ACLs are retained; security groups in
  consuming projects must enforce workload policy. No inbound application
  rules are created by Project 01.
- No Transit Gateway, VPC peering, Route 53, PrivateLink, flow logs, or
  interface endpoints are provisioned in Project 01.
- The S3 backend bucket uses SSE-S3. Consider a customer-managed KMS key where
  organizational policy requires key control, accounting for KMS cost and
  key-policy operations.
- AWS service prices change. Cost figures in project docs are planning
  estimates only.

## Validation record

- Terraform CLI observed in the authoring environment: 1.9.8.
- `terraform fmt -check -recursive`: passed with the local Terraform 1.9.8 CLI.
- `terraform init -backend=false` for `modules/network`: the Terraform core
  constraint now passes, but AWS provider installation failed while retrieving
  release checksums because the registry connection reset. `terraform validate`
  and `terraform test` remain unverified until the provider downloads.
- `modules/alb` formatting passed; validate/tests remain unverified because
  provider installation has the same network limitation.
- AWS plan/apply and deployment: not run; no AWS credentials or explicit
  deployment approval were provided.

Update this file after each project with test commands/results, decisions, and
remaining limitations. Do not mark an AWS deployment as complete based only on
static validation.
