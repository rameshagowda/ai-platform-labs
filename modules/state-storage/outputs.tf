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

output "data_roles" {
  description = "Label => state data-plane role granted (for review and tests)."
  value = merge(
    { for k, ra in azurerm_role_assignment.data_contributor : k => ra.role_definition_name },
    { for k, ra in azurerm_role_assignment.data_reader : k => ra.role_definition_name },
  )
}
