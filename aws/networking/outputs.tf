output "aws_region" {
  description = "Configured AWS region for the networking stack."
  value       = data.aws_region.current.region
}

output "aws_account_id" {
  description = "AWS account ID resolved dynamically from active AWS CLI credentials."
  value       = data.aws_caller_identity.current.account_id
}
