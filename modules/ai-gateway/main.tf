# Azure AI Gateway with a system-assigned identity and key access off: callers use Entra tokens only, and the gateway
# reaches Foundry with its own identity. AI Gateway types have no azurerm schema yet, so azapi sends the body as is
# (pattern from Microsoft's MIT-licensed Terraform reference, Azure/aigateway lab 21).
resource "azapi_resource" "gateway" {
  type      = "Microsoft.ApiManagement/aigateways@2026-11-01"
  name      = var.name
  parent_id = var.resource_group_id
  location  = var.location
  tags      = var.tags

  identity {
    type = "SystemAssigned"
  }

  body = {
    properties = {
      disableLocalAuth = true # no API keys: Entra only (constitution II)
    }
  }

  schema_validation_enabled = false
  response_export_values    = ["properties.frontend.defaultHostname"]

  # Activation can take longer than azapi's default 30 minutes.
  timeouts {
    create = "60m"
  }
}

# The gateway calls each Foundry account with its own identity: Foundry User there, nothing wider.
resource "azurerm_role_assignment" "foundry_user" {
  for_each             = toset(var.foundry_account_ids)
  scope                = each.value
  role_definition_name = "Foundry User"
  principal_id         = azapi_resource.gateway.identity[0].principal_id
  principal_type       = "ServicePrincipal"
  description          = "AI Gateway ${var.name} calls Foundry models"
}
