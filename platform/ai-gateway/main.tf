# AI Gateway: one Entra-only endpoint for the Foundry models, with aliases, a rate limit and telemetry. Its own stack,
# because the gateway is the one fixed-price item: it can be destroyed and rebuilt alone (spec 004, FR-001).
locals {
  tags       = { project = "ailab1", layer = "platform", managed_by = "terraform" }
  foundation = data.terraform_remote_state.foundation.outputs
  foundry    = data.terraform_remote_state.foundry.outputs
}

data "terraform_remote_state" "foundation" {
  backend = "azurerm"
  config = {
    use_azuread_auth     = true
    resource_group_name  = var.state_resource_group_name
    storage_account_name = var.state_storage_account_name
    container_name       = var.state_container_name
    key                  = "platform-foundation.tfstate"
  }
}

data "terraform_remote_state" "foundry" {
  backend = "azurerm"
  config = {
    use_azuread_auth     = true
    resource_group_name  = var.state_resource_group_name
    storage_account_name = var.state_storage_account_name
    container_name       = var.state_container_name
    key                  = "platform-foundry.tfstate"
  }
}

data "azurerm_resource_group" "platform" {
  name = local.foundation.resource_group_name
}

resource "random_string" "suffix" {
  length  = 5
  upper   = false
  special = false
}

module "gateway" {
  source              = "../../modules/ai-gateway"
  name                = "aigw-ailab-${random_string.suffix.result}"
  resource_group_id   = data.azurerm_resource_group.platform.id
  location            = data.azurerm_resource_group.platform.location
  foundry_account_ids = [local.foundry.account_id]
  tags                = local.tags
}

module "models" {
  source             = "../../modules/ai-gateway-models"
  gateway_id         = module.gateway.id
  foundry_account_id = local.foundry.account_id
  foundry_endpoint   = local.foundry.endpoint
  models             = var.models
  aliases            = var.aliases
  alias_users = merge(
    { owner = { principal_id = var.owner_principal_id, aliases = keys(var.aliases) } },
    var.smoke_principal_id == "" ? {} : { smoke = { principal_id = var.smoke_principal_id, aliases = keys(var.aliases) } },
  )
}

module "telemetry" {
  source               = "../../modules/ai-gateway-telemetry"
  gateway_id           = module.gateway.id
  gateway_principal_id = module.gateway.principal_id
  app_insights_id      = local.foundation.app_insights_id
}

# Every gateway model must be a deployment the foundry stack created.
check "models_exist_in_foundry" {
  assert {
    condition     = alltrue([for m in var.models : contains(local.foundry.deployment_names, m.deployment)])
    error_message = "A gateway model names a deployment the foundry stack does not have."
  }
}
