output "aws_region" {
  description = "Configured AWS region for the networking stack."
  value       = data.aws_region.current.region
}

output "aws_account_id" {
  description = "AWS account ID resolved dynamically from active AWS CLI credentials."
  value       = data.aws_caller_identity.current.account_id
}

output "vpc_id" {
  description = "ID of the CloudBridge AWS VPC."
  value       = module.vpc.vpc_id
}

output "vpc_cidr_block" {
  description = "CIDR block of the CloudBridge AWS VPC."
  value       = module.vpc.vpc_cidr_block
}

output "public_subnet_id" {
  description = "ID of the public subnet."
  value       = module.vpc.public_subnet_id
}

output "private_subnet_id" {
  description = "ID of the private subnet."
  value       = module.vpc.private_subnet_id
}

output "availability_zone" {
  description = "Availability zone assigned to the public and private subnets."
  value       = module.vpc.availability_zone
}

output "internet_gateway_id" {
  description = "ID of the VPC Internet Gateway."
  value       = module.vpc.internet_gateway_id
}

output "route_table_ids" {
  description = "Map of public and private route table IDs."
  value       = module.vpc.route_table_ids
}

output "security_group_ids" {
  description = "Map of restricted VPC security group IDs."
  value       = module.vpc.security_group_ids
}
