output "provider_id" {
  description = "Foundry model provider resource id."
  value       = azapi_resource.provider.id
}
output "model_ids" {
  description = "Gateway model resource ids by name."
  value       = { for k, m in azapi_resource.model : k => m.id }
}
output "alias_ids" {
  description = "Alias resource ids by alias name (the scope for AI Gateway Models User)."
  value       = { for k, a in azapi_resource.alias : k => a.id }
}
