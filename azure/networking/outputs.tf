output "azure_location" {
  description = "Configured Azure region for the networking stack."
  value       = module.vnet.location
}

output "azure_tenant_id" {
  description = "Azure tenant ID resolved from the active Azure CLI session."
  value       = data.azurerm_client_config.current.tenant_id
}

output "resource_group_name" {
  description = "Name of the CloudBridge Azure networking Resource Group."
  value       = module.vnet.resource_group_name
}

output "vnet_id" {
  description = "ID of the CloudBridge Azure Virtual Network."
  value       = module.vnet.vnet_id
}

output "vnet_address_space" {
  description = "Address space of the CloudBridge Azure Virtual Network."
  value       = module.vnet.vnet_address_space
}

output "public_subnet_id" {
  description = "ID of the Azure public subnet."
  value       = module.vnet.public_subnet_id
}

output "private_subnet_id" {
  description = "ID of the Azure private subnet."
  value       = module.vnet.private_subnet_id
}

output "network_security_group_ids" {
  description = "Map of Azure Network Security Group IDs."
  value       = module.vnet.network_security_group_ids
}
