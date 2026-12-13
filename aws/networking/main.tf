# AWS Networking Stack — Phase 2 Provider Baseline
# Phase 3 will implement the VPC, public/private subnets, Internet Gateway,
# route tables, and security groups in this configuration.

data "aws_caller_identity" "current" {}

data "aws_region" "current" {}
