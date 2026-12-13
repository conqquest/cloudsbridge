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

### 4. AWS `UnauthorizedOperation` on `ec2:DescribeAvailabilityZones` (SCP Deny)

Observed when running `aws ec2 describe-availability-zones --region ap-south-1`:
- **Error:** `An error occurred (UnauthorizedOperation) ... explicit deny in a service control policy: arn:aws:organizations::550681502676:policy/o-8bwwtsfxig/service_control_policy/p-cofsgflu`.
- **Impact:** Any Terraform `data "aws_availability_zones"` data source will fail during `terraform plan`.
- **Resolution:** Parameterize the availability zone via `var.availability_zone` (defaulting to `"ap-south-1a"`) rather than querying `DescribeAvailabilityZones` dynamically. Before running `terraform apply`, ensure the AWS Organization SCP permits the EC2 VPC creation actions required for deployment.
