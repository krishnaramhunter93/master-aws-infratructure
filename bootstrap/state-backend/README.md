# Terraform State Backend Bootstrap

Creates a versioned, SSE-S3 encrypted, public-access-blocked S3 bucket and a
PAY_PER_REQUEST DynamoDB table for Terraform 1.9.8 S3 backend state locking.
Keep the bootstrap's initial local state secure and migrate it only after the
backend resources are available. Both resources have `prevent_destroy`; remove
that protection only after all dependent state has been migrated and retained
safely.

## Steps

1. Use Terraform 1.9.8+ and temporary AWS credentials. Choose a unique bucket
   name, lock-table name, and region.
2. From this directory run:

   ```powershell
   terraform init
   terraform fmt -check
   terraform validate
   terraform plan -var="aws_region=us-east-1" -var="state_bucket_name=unique-bucket-name" -var="state_lock_table_name=unique-lock-table-name" -out=tfplan
   ```

3. Inspect the target account, region, bucket name, lock-table name, and plan.
   Only after explicit approval, run `terraform apply tfplan`.
4. Copy the output bucket name, lock-table name, and region into the
   environment's ignored `backend.hcl` and initialize that environment with
   `terraform init -backend-config=backend.hcl`.
5. Securely back up the bootstrap `terraform.tfstate`. If migrating bootstrap
   itself to S3, first add an S3 backend block and then run `terraform init
   -migrate-state` with its own distinct state key; do not point bootstrap and
   an environment at the same key.

The backend bucket and lock table are not automatically deleted by environment
cleanup. Configure restrictive bucket policies and optionally a customer-
managed KMS key if required by your security policy. The DynamoDB table uses
on-demand billing; charges depend on lock requests.

The environment role needs narrowly scoped S3 access to its state object
prefix, plus DynamoDB `DescribeTable`, `GetItem`, `PutItem`, and `DeleteItem`
permissions on the lock table. Do not grant unrelated principals access to
state or lock data. Newer Terraform versions support native S3 lockfiles;
migrate the backend deliberately if changing locking methods.
