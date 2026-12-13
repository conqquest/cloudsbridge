# CloudBridge Troubleshooting Guide

> Status: Initial guide. Actual encountered errors and verified resolutions are tracked here and in [implementation-report.md](implementation-report.md).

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
