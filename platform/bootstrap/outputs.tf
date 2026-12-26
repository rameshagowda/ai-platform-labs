# None of these are secrets. They become GitHub repository VARIABLES (not secrets).
output "github_variables" {
  description = "Values for GitHub repo variables."
  value = {
    AZURE_CLIENT_ID         = module.github_oidc.client_id
    AZURE_PLAN_CLIENT_ID    = module.github_plan.client_id
    AZURE_TENANT_ID         = data.azurerm_client_config.current.tenant_id
    AZURE_SUBSCRIPTION_ID   = var.subscription_id
    TFSTATE_RESOURCE_GROUP  = azurerm_resource_group.bootstrap.name
    TFSTATE_STORAGE_ACCOUNT = module.state.name
    TFSTATE_CONTAINER       = module.state.container_name
  }
}
output "oidc_subjects" {
  description = "GitHub OIDC subjects Entra trusts."
  value       = concat(module.github_oidc.subjects, module.github_plan.subjects)
}
