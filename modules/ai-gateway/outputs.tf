output "id" {
  description = "Gateway resource id."
  value       = azapi_resource.gateway.id
}
output "name" {
  description = "Gateway name."
  value       = azapi_resource.gateway.name
}
output "hostname" {
  description = "Gateway default hostname."
  value       = azapi_resource.gateway.output.properties.frontend.defaultHostname
}
output "models_base_url" {
  description = "OpenAI-compatible base URL for models (append /responses or /chat/completions)."
  value       = "https://${azapi_resource.gateway.output.properties.frontend.defaultHostname}/default/models/openai/v1"
}
output "principal_id" {
  description = "Gateway system-assigned identity principal id."
  value       = azapi_resource.gateway.identity[0].principal_id
}
