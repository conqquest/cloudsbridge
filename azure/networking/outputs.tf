output "azure_location" {
  description = "Configured Azure region for the networking stack."
  value       = var.azure_location
}

output "azure_tenant_id" {
  description = "Azure tenant ID resolved from the active Azure CLI session."
  value       = data.azurerm_client_config.current.tenant_id
}
