output "resource_group_name" {
  value       = azurerm_resource_group.this.name
  description = "Resource group that contains the remote state backend."
}

output "storage_account_name" {
  value       = azurerm_storage_account.this.name
  description = "Storage account name for the remote state backend."
}

output "container_name" {
  value       = azurerm_storage_container.this.name
  description = "Blob container name for state objects."
}

output "storage_account_id" {
  value       = azurerm_storage_account.this.id
  description = "Storage account resource ID."
}
