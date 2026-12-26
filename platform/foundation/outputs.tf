output "resource_group_name" {
  description = "Platform resource group name."
  value       = azurerm_resource_group.platform.name
}
output "resource_group_id" {
  description = "Platform resource group id."
  value       = azurerm_resource_group.platform.id
}
output "log_analytics_workspace_id" {
  description = "Log Analytics workspace id."
  value       = module.monitoring.workspace_id
}
output "app_insights_id" {
  description = "Application Insights id."
  value       = module.monitoring.app_insights_id
}
output "app_insights_connection_string" {
  description = "Application Insights connection string."
  value       = module.monitoring.app_insights_connection_string
  sensitive   = true
}
