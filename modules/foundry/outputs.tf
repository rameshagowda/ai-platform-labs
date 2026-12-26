output "account_id" {
  description = "Foundry account resource id."
  value       = azurerm_cognitive_account.this.id
}
output "account_name" {
  description = "Foundry account name."
  value       = azurerm_cognitive_account.this.name
}
output "endpoint" {
  description = "Foundry account endpoint."
  value       = azurerm_cognitive_account.this.endpoint
}
output "account_principal_id" {
  description = "Account system-assigned identity principal id."
  value       = azurerm_cognitive_account.this.identity[0].principal_id
}
output "project_id" {
  description = "Foundry project resource id (scope for agent and user roles)."
  value       = azurerm_cognitive_account_project.this.id
}
output "project_endpoints" {
  description = "Foundry project endpoints (map from the API)."
  value       = azurerm_cognitive_account_project.this.endpoints
}
output "project_principal_id" {
  description = "Project system-assigned identity principal id."
  value       = azurerm_cognitive_account_project.this.identity[0].principal_id
}
output "deployment_names" {
  description = "Model deployment names."
  value       = sort(keys(azurerm_cognitive_deployment.this))
}
