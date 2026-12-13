# Azure Networking Stack — Phase 4 VNet, Subnets, and NSG Infrastructure

data "azurerm_client_config" "current" {}

module "vnet" {
  source = "../../modules/azure-vnet"

  project_name          = var.project_name
  environment           = var.environment
  location              = var.azure_location
  vnet_cidr             = var.vnet_cidr
  public_subnet_cidr    = var.public_subnet_cidr
  private_subnet_cidr   = var.private_subnet_cidr
  app_port              = var.app_port
  public_ingress_rules  = var.public_ingress_rules
  public_egress_rules   = var.public_egress_rules
  private_ingress_rules = var.private_ingress_rules
  private_egress_rules  = var.private_egress_rules
  tags                  = var.tags
}
