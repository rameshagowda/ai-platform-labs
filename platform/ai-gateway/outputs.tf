output "gateway_id" {
  description = "Gateway resource id."
  value       = module.gateway.id
}
output "gateway_name" {
  description = "Gateway name."
  value       = module.gateway.name
}
output "hostname" {
  description = "Gateway hostname."
  value       = module.gateway.hostname
}
output "models_base_url" {
  description = "OpenAI-compatible base URL (append /responses)."
  value       = module.gateway.models_base_url
}
output "principal_id" {
  description = "Gateway identity principal id."
  value       = module.gateway.principal_id
}
output "alias_ids" {
  description = "Alias resource ids by alias name (scope for AI Gateway Models User)."
  value       = module.models.alias_ids
}
output "alias_names" {
  description = "Alias names."
  value       = sort(keys(module.models.alias_ids))
}
