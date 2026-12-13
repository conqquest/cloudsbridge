# CloudBridge Troubleshooting Guide

> Status: Common Terraform, provider, and Phase 5 backend issues. Remote backend provisioning and state migration are **NOT EXECUTED**; see [setup-guide.md](setup-guide.md#4-phase-5-remote-state-opt-in-only).

## Common Issues

### 1. AzureRM 4.x `subscription_id` Required Error

If `terraform plan` or `terraform apply` reports that `subscription_id` is required:

- Verify you are logged into Azure CLI: `az account show --output table`
- Export the active subscription ID dynamically:
  ```bash
  export ARM_SUBSCRIPTION_ID="$(az account show --query id -o tsv)"
  ```

### 2. AWS CLI Authentication Errors

- Verify credentials and region:
  ```bash
  aws sts get-caller-identity
  aws configure get region
  ```

### 3. Docker Permission Denied

- Ensure the Docker daemon is running and your user is in the `docker` group.

### 4. AWS `UnauthorizedOperation` on `ec2:DescribeAvailabilityZones` (SCP Deny)

Observed when running `aws ec2 describe-availability-zones --region ap-south-1`:
- **Error:** `An error occurred (UnauthorizedOperation) ... explicit deny in a service control policy: arn:aws:organizations::550681502676:policy/o-8bwwtsfxig/service_control_policy/p-cofsgflu`.
- **Impact:** Any Terraform `data "aws_availability_zones"` data source will fail during `terraform plan`.
- **Resolution:** Parameterize the availability zone via `var.availability_zone` (defaulting to `"ap-south-1a"`) rather than querying `DescribeAvailabilityZones` dynamically. Before running `terraform apply`, ensure the AWS Organization SCP permits the EC2 VPC creation actions required for deployment.

## Phase 5 Remote State Issues (Future Use)

### S3 backend reports missing bucket or lockfile access denied

- Confirm the selected environment's bucket exists and the `.tfbackend` file uses that environment's bucket and region.
- Confirm the backend identity has `s3:ListBucket` for the state prefix, read/write access to the state object, and read/write/delete access to the `.tflock` object. No IAM policy is created by the bootstrap script.
- Do not disable `use_lockfile` to work around a permissions issue. Restore the intended permission boundary through the approved account process.

### Azure backend cannot authenticate or acquire a Blob lease

- Authenticate with Azure CLI and confirm the intended subscription context. Backend data-plane authentication is separate from the AzureRM provider's management-plane authentication.
- Check `use_azuread_auth = true`, `use_cli = true`, the account/container/blob key values, the storage firewall allowlist, and Storage Blob Data Contributor scope for the backend identity.
- Do not switch to access keys or SAS tokens as a shortcut. The configured storage account disables Shared Key, and secrets must not be placed in backend config files.

### Terraform requests migration after backend configuration changes

- Stop and inspect the selected root, environment backend config, and local state backup. A migration prompt is expected only when moving existing local state to an approved remote backend.
- Do not use `-reconfigure` to bypass a migration decision and do not accept a prompt until the destination and backup are verified. See the setup guide's migration, recovery, and rollback procedure.

### State is missing, stale, or locked

- Stop all writers first. Compare backend object versions and protected backups without printing state contents. Preserve the current and historical versions.
- Do not delete a lock blob, S3 lockfile, or forcibly break an Azure lease until the owner confirms no Terraform process is active. Avoid `terraform state push -force`; use the reviewed recovery procedure.
