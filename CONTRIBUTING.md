# Contributing

Contributions should be small, tested, and documented alongside the affected
project.

## Terraform changes

1. Use the repository's Terraform version requirement and AWS provider
   constraints; do not add unpinned providers or expose credentials.
2. Keep modules focused and expose only necessary inputs and outputs.
3. Run `terraform fmt -recursive`, `terraform validate`, and relevant
   `terraform test` commands after initializing providers.
4. Inspect the plan and document cost/security implications. Do not apply or
   destroy infrastructure in CI.
5. Update project documentation and `MASTER_PROGRESS.md` with actual validation
   evidence and limitations.

Never include `.tfstate*`, `.tfplan`, local backend configuration, credentials,
or real secret values in a pull request.
