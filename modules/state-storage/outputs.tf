output "id" {
  description = "Storage account resource id."
  value       = azurerm_storage_account.this.id
}
output "name" {
  description = "Storage account name."
  value       = azurerm_storage_account.this.name
}
output "container_name" {
  description = "State container name."
  value       = azurerm_storage_container.state.name
}
