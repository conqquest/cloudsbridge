# AWS Networking Stack — Phase 3 VPC & Subnet Infrastructure

data "aws_caller_identity" "current" {}

data "aws_region" "current" {}

module "vpc" {
  source = "../../modules/aws-vpc"

  project_name            = var.project_name
  environment             = var.environment
  vpc_cidr                = var.vpc_cidr
  public_subnet_cidr      = var.public_subnet_cidr
  private_subnet_cidr     = var.private_subnet_cidr
  availability_zone       = var.availability_zone
  map_public_ip_on_launch = var.map_public_ip_on_launch
  app_port                = var.app_port
  public_ingress_rules    = var.public_ingress_rules
  public_egress_rules     = var.public_egress_rules
  private_ingress_rules   = var.private_ingress_rules
  private_egress_rules    = var.private_egress_rules
  tags                    = var.tags
}
