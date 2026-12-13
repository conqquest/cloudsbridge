#!/usr/bin/env bash
set -euo pipefail

usage() {
  cat <<'USAGE'
Usage: bootstrap-aws-state.sh <dev|prod> --create-storage

Creates an S3 state bucket and configures public access blocking, ownership,
versioning, SSE-S3 encryption, and a TLS-only bucket policy. It does not create
or modify IAM permissions. Requires AWS CLI credentials already available.
USAGE
}

if [[ $# -ne 2 || ( "$2" != "--create-storage" ) ]]; then
  usage >&2
  echo "No resources created. Pass --create-storage only after separate approval." >&2
  exit 2
fi

environment="$1"
case "$environment" in
  dev|prod) ;;
  *) usage >&2; exit 2 ;;
esac

region="${AWS_REGION:-${AWS_DEFAULT_REGION:-}}"
if [[ -z "$region" ]]; then
  echo "Set AWS_REGION (or AWS_DEFAULT_REGION) to the state bucket region." >&2
  exit 2
fi

account_id="$(aws sts get-caller-identity --query Account --output text)"
bucket="cloudbridge-tfstate-${account_id}-${region}-${environment}"

echo "Creating/configuring S3 state bucket: ${bucket} (${environment})"
if ! aws s3api head-bucket \
  --bucket "$bucket" \
  --expected-bucket-owner "$account_id" >/dev/null 2>&1; then
  if [[ "$region" == "us-east-1" ]]; then
    aws s3api create-bucket --bucket "$bucket" --region "$region"
  else
    aws s3api create-bucket \
      --bucket "$bucket" \
      --region "$region" \
      --create-bucket-configuration "LocationConstraint=${region}"
  fi
fi

aws s3api put-public-access-block \
  --bucket "$bucket" \
  --public-access-block-configuration \
  BlockPublicAcls=true,IgnorePublicAcls=true,BlockPublicPolicy=true,RestrictPublicBuckets=true

aws s3api put-bucket-ownership-controls \
  --bucket "$bucket" \
  --ownership-controls 'Rules=[{ObjectOwnership=BucketOwnerEnforced}]'

aws s3api put-bucket-versioning \
  --bucket "$bucket" \
  --versioning-configuration Status=Enabled

aws s3api put-bucket-encryption \
  --bucket "$bucket" \
  --server-side-encryption-configuration \
  '{"Rules":[{"ApplyServerSideEncryptionByDefault":{"SSEAlgorithm":"AES256"}}]}'

policy_file="$(mktemp)"
trap 'rm -f "$policy_file"' EXIT
cat >"$policy_file" <<POLICY
{
  "Version": "2012-10-17",
  "Statement": [{
    "Sid": "DenyInsecureTransport",
    "Effect": "Deny",
    "Principal": "*",
    "Action": "s3:*",
    "Resource": ["arn:aws:s3:::${bucket}", "arn:aws:s3:::${bucket}/*"],
    "Condition": {"Bool": {"aws:SecureTransport": "false"}}
  }]
}
POLICY
aws s3api put-bucket-policy --bucket "$bucket" --policy "file://${policy_file}"

echo "Bucket configured. State access still requires a separately managed, least-privilege IAM policy."
echo "Use the matching backends/aws/${environment}.s3.tfbackend.example after replacing its placeholders."
