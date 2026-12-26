output "workspace_id" {
  description = "Log Analytics workspace id."
  value       = azurerm_log_analytics_workspace.this.id
}
output "app_insights_id" {
  description = "Application Insights component id."
  value       = azapi_resource.app_insights.id
}
output "app_insights_connection_string" {
  description = "Application Insights connection string (contains the instrumentation key)."
  value       = azapi_resource.app_insights.output.properties.ConnectionString
  sensitive   = true
}
