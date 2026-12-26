# What the gateway serves: a Foundry provider (gateway identity, no key), one gateway model per Foundry deployment,
# aliases that callers name in "model", the gateway-wide rate limit, and who may call each alias.
# Body shapes follow Microsoft's reference (Azure/aigateway lab 21, MIT) and the portal-built gateway (inventory 2026-12-23).
locals {
  workspace_id = "${var.gateway_id}/workspaces/default"
  # AI Gateway Models User (built-in; id from Microsoft's reference). Granted per alias, never on the gateway.
  models_user_role_id = "a6b68e3d-a1f0-4c60-8678-237c050cf4ea"
  subscription_id     = split("/", var.gateway_id)[2]

  # Each alias body: backends, then the selection order the portal writes for that routing style.
  alias_bodies = {
    for name, a in var.aliases : name => merge(
      {
        backendModels = [for b in a.backends : merge(
          { resourceId = azapi_resource.model[b.model].id },
          b.weight == null ? {} : { weight = b.weight },
          b.priority == null ? {} : { priority = b.priority },
          a.auto_selection == null ? {} : { selectorModelName = var.models[b.model].deployment },
        )]
        selectionOrder = (a.session_affinity_header != null ? ["sessionBackendPreference", "priority"] :
        a.auto_selection != null ? ["priority", "autoModelSelection"] : ["priority"])
      },
      a.session_affinity_header == null ? {} : {
        sessionBackendPreference = {
          key = "@cel('${a.session_affinity_header}' in request.headers ? request.headers['${a.session_affinity_header}'][0] : '')"
        }
      },
      a.auto_selection == null ? {} : {
        autoModelSelection = {
          objective               = a.auto_selection
          allowedRequestOverrides = ["filterModelsForToolCompatibility", "filterModelsForParameterCompatibility"]
        }
      },
    )
  }

  alias_grants = merge([
    for label, u in var.alias_users : { for alias in u.aliases : "${label}/${alias}" => { principal_id = u.principal_id, alias = alias } }
  ]...)
}

resource "azapi_resource" "provider" {
  type      = "Microsoft.ApiManagement/aigateways/workspaces/modelProviders@2026-11-01"
  name      = var.provider_name
  parent_id = local.workspace_id

  body = {
    properties = {
      modelProviderType = "Foundry"
      displayName       = var.provider_name
      foundry = {
        endpoint    = { url = endswith(var.foundry_endpoint, "/") ? var.foundry_endpoint : "${var.foundry_endpoint}/" }
        resourceIds = [var.foundry_account_id]
      }
      authentication = { managedIdentity = { resource = "https://cognitiveservices.azure.com/" } } # gateway identity, no key
    }
  }

  schema_validation_enabled = false
}

resource "azapi_resource" "model" {
  for_each  = var.models
  type      = "Microsoft.ApiManagement/aigateways/workspaces/modelProviders/models@2026-11-01"
  name      = each.key
  parent_id = azapi_resource.provider.id

  body = {
    properties = {
      displayName        = each.value.deployment
      supportedEndpoints = each.value.endpoints
      deployment = {
        resourceId   = "${var.foundry_account_id}/deployments/${each.value.deployment}"
        modelName    = each.value.deployment
        modelVersion = each.value.version
      }
    }
  }

  schema_validation_enabled = false
}

resource "azapi_resource" "alias" {
  for_each  = var.aliases
  type      = "Microsoft.ApiManagement/aigateways/workspaces/aliases@2026-11-01"
  name      = each.key
  parent_id = local.workspace_id

  body = { properties = local.alias_bodies[each.key] }

  schema_validation_enabled = false
}

# Gateway-wide policies live on the service-created "default" workspace. A PATCH of its policies array only: declaring
# the workspace as a new resource would replace it. Terraform owns the whole array (nothing is set by hand here).
resource "azapi_update_resource" "workspace_policies" {
  type        = "Microsoft.ApiManagement/aigateways/workspaces@2026-11-01"
  resource_id = local.workspace_id

  body = {
    properties = {
      policies = [{
        type       = "requestRateLimit"
        count      = var.rate_limit.count
        period     = var.rate_limit.period
        counterKey = ["identity"]
        scope      = "workspace"
      }]
    }
  }
}

resource "azurerm_role_assignment" "alias_user" {
  for_each           = local.alias_grants
  scope              = azapi_resource.alias[each.value.alias].id
  role_definition_id = "/subscriptions/${local.subscription_id}/providers/Microsoft.Authorization/roleDefinitions/${local.models_user_role_id}"
  principal_id       = each.value.principal_id
  description        = "AI Gateway Models User on alias ${each.value.alias} (${split("/", each.key)[0]})"
}
