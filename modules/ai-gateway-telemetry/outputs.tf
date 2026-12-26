output "exporter_id" {
  description = "Telemetry exporter resource id."
  value       = azapi_resource.exporter.id
}
output "data_collection_rule_id" {
  description = "App Insights Data Collection Rule the gateway writes to."
  value       = data.azapi_resource.app_insights.output.dcr_id
}
