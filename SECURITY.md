# Security Policy

## Reporting

Do not publish credentials, state files, account identifiers, or sensitive
infrastructure details in an issue. Report suspected vulnerabilities privately
to the repository owner.

## Secure use

- Use temporary AWS credentials (AWS IAM Identity Center, role assumption, or
  GitHub OIDC). Never commit access keys, tokens, private keys, or secret values.
- Do not commit Terraform state, plan files, backend configuration, or
  `*.tfvars` files. State and saved plans can contain sensitive values.
- Restrict the state bucket to the Terraform operators/roles that need it.
  Enable versioning, server-side encryption, and public-access blocking.
- Use separate AWS accounts and state for production; apply least privilege and
  review plans before execution.
- Keep databases and application subnets private. Add only workload-required
  security-group rules; do not treat a network ACL as a replacement for them.
- Set budgets and alerts before enabling NAT, load balancers, databases,
  Kubernetes, managed Kafka, or observability services.
- Never run `terraform apply` or `terraform destroy` without explicitly
  reviewing and approving the exact operation.

This educational repository is not a security certification or compliance
control. Adapt policies, encryption, logging, retention, and access controls to
your organization.
