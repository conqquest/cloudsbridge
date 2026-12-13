output "resource_group_id" {
  description = "ID of the Azure Resource Group."
  value       = azurerm_resource_group.this.id
}

output "resource_group_name" {
  description = "Name of the Azure Resource Group."
  value       = azurerm_resource_group.this.name
}

output "location" {
  description = "Azure region of the networking resources."
  value       = azurerm_resource_group.this.location
}

output "vnet_id" {
  description = "ID of the Azure Virtual Network."
  value       = azurerm_virtual_network.this.id
}

output "vnet_name" {
  description = "Name of the Azure Virtual Network."
  value       = azurerm_virtual_network.this.name
}

output "vnet_address_space" {
  description = "Address space of the Azure Virtual Network."
  value       = azurerm_virtual_network.this.address_space
}

output "public_subnet_id" {
  description = "ID of the public subnet."
  value       = azurerm_subnet.public.id
}

output "public_subnet_address_prefixes" {
  description = "Address prefixes of the public subnet."
  value       = azurerm_subnet.public.address_prefixes
}

output "private_subnet_id" {
  description = "ID of the private subnet."
  value       = azurerm_subnet.private.id
}

output "private_subnet_address_prefixes" {
  description = "Address prefixes of the private subnet."
  value       = azurerm_subnet.private.address_prefixes
}

output "public_nsg_id" {
  description = "ID of the public-tier Network Security Group."
  value       = azurerm_network_security_group.public_app.id
}

output "private_nsg_id" {
  description = "ID of the private-tier Network Security Group."
  value       = azurerm_network_security_group.private.id
}

output "network_security_group_ids" {
  description = "Map of Network Security Group IDs keyed by tier."
  value = {
    public_app = azurerm_network_security_group.public_app.id
    private    = azurerm_network_security_group.private.id
  }
}
