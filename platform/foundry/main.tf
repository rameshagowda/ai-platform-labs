# Foundry: models and the agents' project, in the platform resource group from foundation.
locals {
  tags       = { project = "ailab1", layer = "platform", managed_by = "terraform" }
  foundation = data.terraform_remote_state.foundation.outputs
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

data "azurerm_resource_group" "platform" {
  name = local.foundation.resource_group_name
}

resource "random_string" "suffix" {
  length  = 5
  upper   = false
  special = false
}

module "foundry" {
  source                         = "../../modules/foundry"
  name                           = "foundry-ailab-${random_string.suffix.result}"
  project_name                   = "proj-ailab-agents"
  resource_group_name            = data.azurerm_resource_group.platform.name
  location                       = data.azurerm_resource_group.platform.location
  deployments                    = var.deployments
  app_insights_id                = local.foundation.app_insights_id
  app_insights_connection_string = local.foundation.app_insights_connection_string
  project_role_assignments = merge(
    { owner = { principal_id = var.owner_principal_id, role = "Foundry User" } },
    var.smoke_principal_id == "" ? {} : { smoke = { principal_id = var.smoke_principal_id, role = "Foundry User" } },
  )
  tags = local.tags
}
