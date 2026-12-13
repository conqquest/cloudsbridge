# CloudBridge Setup Guide

> Status: AWS and Azure networking are implemented and can be initialized, validated, and planned. Both use local state; remote state, application, Kubernetes, CI/CD, Atlantis, and security/cost tooling remain future work.

## 1. Prerequisites

Ensure the following tools are installed and verified:

- `git`
- `terraform` (`>= 1.10.0`)
- `aws` CLI
- `az` CLI
- `docker` (with running daemon)
- `kubectl` and `minikube` (or `kind`)
- `curl` and `jq`

## 2. Cloud Authentication

### AWS

Configure AWS CLI credentials (without storing credentials in the repository):

```bash
aws sts get-caller-identity
aws configure get region   # expected: ap-south-1
```

### Azure

Authenticate with Azure CLI and verify the active subscription:

```bash
az login
az account show --output table
```

Export the subscription ID dynamically before running Terraform against Azure stacks:

```bash
export ARM_SUBSCRIPTION_ID="$(az account show --query id -o tsv)"
```

## 3. Formatting, Initialization, and Validation

```bash
terraform fmt -check -recursive

# AWS networking
cd aws/networking
terraform init
terraform validate

# Azure networking
cd ../../azure/networking
terraform init
terraform validate
terraform plan -input=false
```

The Azure plan currently reports 15 additions, while AWS reports 16. Planning is not deployment; neither stack has been applied. Review plan output locally because Terraform outputs include cloud identity metadata.

## 4. Phase 5 — Remote State (Opt-In Only)

### Current state

The AWS and Azure roots still use Terraform's local backend. The backend examples are deliberately outside both roots, and the bootstrap scripts have not been run. No remote storage exists as a result of this phase. Do not copy a backend block into a root or run `terraform init -migrate-state` until provisioning and migration are separately approved.

### Design and files

- AWS uses one S3 bucket per environment, with the AWS account and region included in the generated bucket name. The object key is `networking/terraform.tfstate` inside that environment's bucket. The S3 native `.tflock` object is enabled.
- Azure uses one StorageV2 account, resource group, and `tfstate` container per environment. Blob keys are `networking-dev.tfstate` and `networking-prod.tfstate`; Azure Blob leases provide locking.
- AWS and Azure do not share state. Development and production do not share a bucket/account. Separate environment buckets/accounts also make independent identity and network access policies possible.
- Backend blocks and safe, credential-free partial configs are under `backends/aws/` and `backends/azure/`. Replace the resource-name placeholders only in a private local copy; generated `*.tfbackend` files are ignored by Git.
- `scripts/bootstrap-aws-state.sh` and `scripts/bootstrap-azure-state.sh` are provisioning scripts. They require an explicit `--create-storage` flag and were **NOT EXECUTED**.

### Manual bootstrap prerequisites (future, not performed)

1. Review current AWS and Azure account, network, and pricing constraints. Choose an approved region and trusted network path. Use separate identities for dev and prod.
2. Ensure the operator already has the required permissions. The scripts do not assign IAM/RBAC roles or change cloud permissions. AWS needs permissions to create/configure the bucket. Azure needs storage-account management permissions and a pre-existing Blob data role to create the container; the Terraform backend principal needs **Storage Blob Data Contributor** scoped to its environment's container.
3. For AWS, set `AWS_REGION` and run the script for one environment only after approval. Record the generated bucket name in that environment's private backend config. Review the environment-scoped IAM policy before use: `s3:ListBucket` for that state's key prefix, `s3:GetObject`/`s3:PutObject` on the state object, and `s3:GetObject`/`s3:PutObject`/`s3:DeleteObject` on the `.tflock` object. Do not grant state delete to the runtime role.
4. For Azure, set `AZURE_LOCATION`, `CLOUDBRIDGE_STATE_SUFFIX` (4–8 lowercase letters/digits), and `CLOUDBRIDGE_TFSTATE_ALLOWED_IP` (trusted IPv4 address/CIDR), then run for one environment only after approval. The script does not expose or use storage keys. Add approved runner network access explicitly; a private endpoint is preferable for a fixed private runner.
5. Verify storage encryption, versioning, retention, TLS, public-access settings, firewall rules, and identity scope using cloud consoles/CLIs before Terraform uses the backend.

### Future backend initialization and migration

These commands document a future procedure only; they were not run. From a protected checkout, back up any existing local state to an access-controlled location outside Git and verify the backup can be read. State backups may contain secrets. Do not display them or upload them to an unapproved service.

For the chosen environment, copy that cloud's `backend.tf.example` into the corresponding Terraform root as `backend.tf`, then copy the matching `.tfbackend.example` to a private `*.tfbackend` file and replace its placeholders. Check that no credentials are present. Example commands from repository root:

```bash
# AWS dev — future only
cp backends/aws/backend.tf.example aws/networking/backend.tf
cp backends/aws/dev.s3.tfbackend.example /secure/path/aws-dev.tfbackend
cd aws/networking
terraform init -input=false -backend-config=/secure/path/aws-dev.tfbackend -migrate-state
```

```bash
# Azure dev — future only
cp backends/azure/backend.tf.example azure/networking/backend.tf
cp backends/azure/dev.azurerm.tfbackend.example /secure/path/azure-dev.tfbackend
export ARM_SUBSCRIPTION_ID="$(az account show --query id -o tsv)"
cd azure/networking
terraform init -input=false -backend-config=/secure/path/azure-dev.tfbackend -migrate-state
```

Use the `prod` examples only from the prod root/environment after a separate review. Read every migration prompt and confirm the destination environment before accepting. Do not use `-force-copy`, `-reconfigure`, `terraform state push -force`, or concurrent Terraform operations as a shortcut. After a migration, verify the backend identity and key, run `terraform state list` without printing state values, and run `terraform plan -refresh-only` or a normal read-only plan as approved. Require an empty/no-op plan before any later apply. Keep the protected local backup until recovery checks and review are complete; never delete the old state as cleanup.

### Backup, recovery, and rollback

- AWS S3 versioning preserves prior object versions; Azure Blob versioning and 30-day soft delete preserve recoverable versions/deletions. Protect access to older versions as strictly as current state.
- If state looks missing or unexpected, stop all Terraform writers, preserve the current object/version, and compare state lineage/serial and object history with the last known-good backup. Restore through the storage service only under an approved recovery plan, then run a plan before any apply. Never blindly overwrite remote state or force-push a state file.
- To roll a migration back, stop all writers, make protected copies of both local and remote state, and migrate back using the appropriate backend configuration with a reviewed `terraform init -migrate-state`. Do not delete the remote copy after rollback; retain it until the incident/review is closed.
- S3 native lockfiles and Azure Blob leases should normally release automatically. Investigate the active operation before considering a manual unlock; never delete a lock object or break a lease while another Terraform process may be running.

### Cost notes

No cost estimate was generated. S3 storage, requests, and retained versions are metered; SSE-S3 avoids a separate customer-managed KMS key charge. Azure Standard_LRS Blob storage, transactions, and retained versions are metered. The separate production storage boundary adds another account/bucket to maintain. Versioning and soft delete improve recovery but can grow storage over time. Check current regional prices and expected state churn before provisioning; do not add aggressive version expiry without an approved recovery-retention policy.
