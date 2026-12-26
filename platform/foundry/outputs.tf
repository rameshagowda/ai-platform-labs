output "account_id" {
  description = "Foundry account id (004: gateway model import and its role)."
  value       = module.foundry.account_id
}
output "account_name" {
  description = "Foundry account name."
  value       = module.foundry.account_name
}
output "endpoint" {
  description = "Foundry account endpoint."
  value       = module.foundry.endpoint
}
output "project_id" {
  description = "Project id (007: agent roles, azd AZURE_AI_PROJECT_ID)."
  value       = module.foundry.project_id
}
output "project_endpoints" {
  description = "Project endpoints (007: azd AZURE_AI_PROJECT_ENDPOINT)."
  value       = module.foundry.project_endpoints
}
output "deployment_names" {
  description = "Model deployment names (004: gateway models and aliases)."
  value       = module.foundry.deployment_names
}
