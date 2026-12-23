# None of these are secrets: they go into GitHub as repository VARIABLES (not secrets).
output "AZURE_CLIENT_ID" { value = azuread_application.github.client_id }
output "AZURE_TENANT_ID" { value = data.azurerm_client_config.me.tenant_id }
output "AZURE_SUBSCRIPTION_ID" { value = var.subscription_id }
output "TFSTATE_RESOURCE_GROUP" { value = azurerm_resource_group.bootstrap.name }
output "TFSTATE_STORAGE_ACCOUNT" { value = azurerm_storage_account.tfstate.name }
output "TFSTATE_CONTAINER" { value = azurerm_storage_container.tfstate.name }
