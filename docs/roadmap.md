# Roadmap, Architecture, and Prerequisites

## Learning progression

Each project should be completed in order, with a design review, an inexpensive
default configuration, tests, cleanup, and a progress update before moving on.

| Project | Primary deliverable | Important dependencies / cost gates |
|---|---|---|
| 01 Networking | Multi-AZ VPC module and isolated dev state | NAT disabled by default; no app running |
| 02 HA web app | ALB + EC2 Auto Scaling + HTTPS | Domain/certificate and always-on compute/ALB |
| 03 Serverless | Event-driven upload/processing pipeline | Mostly usage-priced; set quotas and retention |
| 04 Data services | PostgreSQL/Aurora/Redis with recovery exercise | DB instance-hours and storage; optional |
| 05 ECS microservices | Spring Boot services on ECS/Fargate | Image storage and compute hours |
| 06 EKS | Managed Kubernetes, Helm, autoscaling | EKS cluster and worker costs even when idle |
| 07 Messaging | Kafka and AWS messaging integration | MSK broker-hours/storage; expensive optional |
| 08 CI/CD | GitHub Actions with AWS OIDC | Runner usage; no long-lived credentials |
| 09 Security | IAM, KMS, secrets, audit and threat detections | Some detections and key operations are billed |
| 10 Observability | Logs, traces, Prometheus/Grafana and SLOs | Ingestion, retention, metrics and hosted service costs |
| 11 Multi-account | Isolated environments and recovery design | Multiple accounts; cross-region transfer/storage |
| 12 Capstone | E-commerce application and operational runbooks | Largest cumulative cost; deploy only for exercises |

## Concept ladder

1. **Provider and resource:** a provider configures Terraform's AWS API client;
   a resource describes an object Terraform should manage.
2. **Inputs and outputs:** variables parameterize a module; outputs expose
   selected results to a caller without coupling modules to internal details.
3. **Data sources and locals:** data sources read existing AWS facts; locals
   name and reuse derived values.
4. **Modules and iteration:** modules compose reusable infrastructure;
   `for_each` gives stable, named instances (preferred here over index-sensitive
   `count` for subnets).
5. **Dependencies and lifecycle:** references infer dependencies. Lifecycle
   rules can alter replacement/deletion behavior and should not be used to hide
   unsafe plans.
6. **Remote state and locking:** encrypted S3 stores shared state; a DynamoDB
   table serializes writers for the repository's Terraform 1.9.8 baseline.
   State is sensitive data. Newer Terraform versions support native S3
   lockfiles; migrate deliberately before changing the backend configuration.
7. **Workspaces and isolation:** workspaces select state instances but do not
   isolate AWS accounts, permissions, credentials, or blast radius. Use
   separate environment roots and accounts for meaningful isolation.
8. **Import and state operations:** import existing resources deliberately,
   back up state securely, inspect plans, and use state commands only with an
   understood recovery path.
9. **Aliases and multi-region/account:** explicit provider aliases and
   assume-role boundaries make cross-account/region ownership reviewable.
10. **Testing and operations:** format, validate, test, scan, plan, drift-check,
    and document version constraints and recovery procedures.

## High-level architecture

Project 01's VPC contains public, application-private, and database-private
subnets in at least two AZs. The IGW is reachable only from public subnet routes.
An optional per-AZ NAT gateway provides private subnet egress; the default is
no NAT. A free S3 gateway endpoint allows private route tables to reach S3
without NAT. No database or application compute is created by the networking
project.

```mermaid
flowchart TB
  Internet((Internet)) --> IGW[Internet Gateway]
  subgraph VPC["VPC across 2+ Availability Zones"]
    subgraph AZ1["AZ 1"]
      Pub1[Public subnet]
      App1[Private application subnet]
      Db1[Private database subnet]
      Nat1[Optional NAT Gateway]
    end
    subgraph AZ2["AZ 2"]
      Pub2[Public subnet]
      App2[Private application subnet]
      Db2[Private database subnet]
      Nat2[Optional NAT Gateway]
    end
    S3EP[S3 Gateway Endpoint]
  end
  IGW --> Pub1
  IGW --> Pub2
  Pub1 -. optional outbound route .-> Nat1
  Pub2 -. optional outbound route .-> Nat2
  App1 --> S3EP
  App2 --> S3EP
  Db1 --> S3EP
  Db2 --> S3EP
```

## Planned repository layout

```text
bootstrap/state-backend/     Encrypted/versioned S3 backend bucket
modules/network/             VPC, subnets, routes, optional NAT and S3 endpoint
modules/alb/                 ALB, target group, optional ACM and Route 53 HTTPS
modules/{compute,serverless,database,...}/
environments/{dev,test,staging,prod}/
projects/01-networking/      Requirements, diagram, operating guide, costs
applications/{frontend,services}/
kubernetes/ helm/
scripts/ tests/
docs/ diagrams/
.github/workflows/
```

## Common requirements

- Terraform 1.9.8+; use a version manager or pinned CI setup when automated
  workflows are added.
- AWS CLI v2 and temporary credentials scoped to a dedicated learning account.
- At least two AZs available in the chosen region; use the exact subnet map
  supplied in the environment root.
- Review quotas, budgets, pricing, and organizational policy before each plan.
- Terraform test support is built into Terraform; provider downloads are
  required for validation and tests.

## Cost categories by stage

| Stage | Services with potentially material recurring/usage charges |
|---|---|
| 01 | NAT Gateway hours/GB, public IPv4, state bucket requests/storage, DynamoDB lock requests, data transfer |
| 02 | ALB hours/LCUs, EC2/EBS, public IPv4, Route 53 hosted zone/domain, certificates |
| 03 | Lambda requests/duration, SQS/SNS requests, DynamoDB capacity/storage, S3 |
| 04 | RDS/Aurora/Redis instance-hours, storage, backup retention, transfer |
| 05 | Fargate vCPU/memory hours, ECR storage, ALB, logs |
| 06 | EKS control plane, EC2/Fargate nodes, load balancers, NAT, EBS, observability |
| 07 | MSK broker-hours/storage, data transfer, managed connector costs |
| 08 | CI runner minutes, ECR, artifact storage |
| 09 | KMS keys/requests, Secrets Manager secrets/API calls, GuardDuty/Security Hub |
| 10 | CloudWatch ingestion/retention, X-Ray traces, metrics and managed dashboards |
| 11 | Duplicated regional stacks, inter-region transfer, replicated storage |
| 12 | Combined application/data/compute/platform and observability costs |

No estimate is a quote. Use AWS Pricing Calculator with the selected region,
resource sizes, data volumes, and hours before deployment; create AWS Budgets
alerts and delete temporary resources promptly.

## Service coverage map

This is the intended learning map, not a claim that every service is already
deployed. Optional services require a design and cost review when their project
is implemented.

| Area | Planned services | Project |
|---|---|---|
| Networking | VPC, public/private subnets, IGW, NAT, route tables, security groups, NACLs, VPC endpoints, peering, Transit Gateway, Route 53, PrivateLink | 01, 02, 11 |
| Compute | EC2, Auto Scaling, ALB, NLB, ECS/Fargate, EKS, Lambda, AWS Batch | 02, 03, 05, 06 |
| Storage | S3, EBS, EFS, AWS Backup, lifecycle policies, cross-region replication | 03, 04, 06, 11 |
| Databases | RDS PostgreSQL, Aurora PostgreSQL, DynamoDB, ElastiCache Redis, read replicas, Multi-AZ, backup/recovery | 03, 04, 12 |
| Messaging | SQS, SNS, EventBridge, MSK/Kafka, Kinesis, Step Functions, DLQs | 03, 07, 12 |
| Security | IAM roles/policies, IAM Identity Center, KMS, Secrets Manager, Parameter Store, WAF, Shield, GuardDuty, Security Hub, Config, ACM | 02, 08, 09, 11 |
| Observability | CloudWatch, CloudTrail, X-Ray, Logs/Alarms, VPC Flow Logs, Prometheus, Grafana | 01, 02, 09, 10 |
| Delivery | GitHub Actions, CodeBuild/CodePipeline, ECR, Terraform validation/scanning, automated deploy, blue-green/canary/rollback | 05, 08, 12 |

## Well-Architected alignment

- **Operational excellence:** repeatable Terraform, tested modules, runbooks,
  change review, and recorded validation.
- **Security:** temporary credentials, least privilege, encrypted state,
  private data tiers, and explicit approval gates.
- **Reliability:** multi-AZ designs, health checks, backup/restore exercises,
  and separately scoped disaster recovery.
- **Performance efficiency:** choose services and capacity from measured
  requirements; instrument before tuning.
- **Cost optimization:** cost estimate and budget before each deployment;
  costly resources disabled by default and cleaned up after exercises.
- **Sustainability:** right-size and stop/delete learning workloads, reduce
  unnecessary data retention, and avoid idle always-on resources.

## Project delivery template

Each project should have its own requirements, high/low-level architecture and
Mermaid diagram, repository map, runnable source, deployment/cleanup commands,
security and tests, monitoring, cost estimate, troubleshooting and DR notes,
interview Q&A, portfolio summary, and completion checklist. Project 01 provides
the initial template; future project material is added only when implemented.
