# Foundry: AI Services account (Entra-only), one project, pinned model deployments, App Insights connection.

resource "azurerm_cognitive_account" "this" {
  name                          = var.name
  resource_group_name           = var.resource_group_name
  location                      = var.location
  kind                          = "AIServices"
  sku_name                      = "S0"
  custom_subdomain_name         = var.name # required for Entra auth
  local_auth_enabled            = false    # no API keys: Entra tokens only
  project_management_enabled    = true
  public_network_access_enabled = true # lab: no private networking (see README)
  tags                          = var.tags

  identity {
    type = "SystemAssigned"
  }
}

resource "azurerm_cognitive_account_project" "this" {
  name                 = var.project_name
  cognitive_account_id = azurerm_cognitive_account.this.id
  location             = var.location
  display_name         = var.project_name
  description          = "Waterdown Mutual agents (fictional). Managed by Terraform."
  tags                 = var.tags

  identity {
    type = "SystemAssigned"
  }
}

resource "azurerm_cognitive_deployment" "this" {
  for_each               = var.deployments
  name                   = each.key
  cognitive_account_id   = azurerm_cognitive_account.this.id
  rai_policy_name        = var.content_filter
  version_upgrade_option = "NoAutoUpgrade"

  model {
    format  = "OpenAI"
    name    = each.value.model
    version = each.value.version
  }

  sku {
    name     = each.value.sku
    capacity = each.value.capacity
  }
}

# AppInsights is not a category of azurerm's project connection resources (5.16), so azapi.
# Same shape as the portal-built connection: project managed identity, no key in the connection.
resource "azapi_resource" "app_insights_connection" {
  type      = "Microsoft.CognitiveServices/accounts/projects/connections@2025-06-01"
  name      = "appinsights"
  parent_id = azurerm_cognitive_account_project.this.id
  body = {
    properties = {
      category = "AppInsights"
      authType = "ProjectManagedIdentity"
      target   = var.app_insights_id
      metadata = {
        ApiType                             = "Azure"
        ResourceId                          = var.app_insights_id
        ApplicationInsightsConnectionString = var.app_insights_connection_string
      }
    }
  }
  schema_validation_enabled = false
}

resource "azurerm_role_assignment" "project" {
  for_each             = var.project_role_assignments
  scope                = azurerm_cognitive_account_project.this.id
  role_definition_name = each.value.role
  principal_id         = each.value.principal_id
  description          = "Foundry project access: ${each.key}"
}
