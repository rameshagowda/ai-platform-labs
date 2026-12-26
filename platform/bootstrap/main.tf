# Bootstrap: created ONCE, never torn down. Holds Terraform state and the GitHub OIDC identity
# that the platform-up / platform-down / domain-deploy workflows use. Run locally with `az login`.
data "azurerm_client_config" "current" {}

locals {
  tags = merge(var.tags, { project = "ailab1", layer = "bootstrap", managed_by = "terraform" })
}

resource "random_string" "suffix" {
  length  = 5
  upper   = false
  special = false
}

resource "azurerm_resource_group" "bootstrap" {
  name     = var.resource_group_name
  location = var.location
  tags     = local.tags
}

module "github_oidc" {
  source              = "../../modules/github-oidc"
  display_name        = "ailabs-github-oidc"
  github_repo         = var.github_repo
  github_ids          = var.github_ids
  github_environments = var.github_environments
  owner_object_ids    = [data.azurerm_client_config.current.object_id]
}

# Read-only identity for `terraform plan` on pull requests (environment "plan", no approval).
# Reader on the subscription + Blob Data Reader on state (PR plans run with -lock=false). It cannot change Azure.
module "github_plan" {
  source              = "../../modules/github-oidc"
  display_name        = "ailabs-github-plan"
  github_repo         = var.github_repo
  github_ids          = var.github_ids
  github_environments = ["plan"]
  owner_object_ids    = [data.azurerm_client_config.current.object_id]
}

resource "azurerm_role_assignment" "plan_reader" {
  scope                = "/subscriptions/${var.subscription_id}"
  role_definition_name = "Reader"
  principal_id         = module.github_plan.service_principal_object_id
  description          = "GitHub PR plans: read-only view of the subscription."
}

module "state" {
  source              = "../../modules/state-storage"
  name                = "sttfailabs${random_string.suffix.result}"
  resource_group_name = azurerm_resource_group.bootstrap.name
  location            = azurerm_resource_group.bootstrap.location
  tags                = local.tags
  data_contributor_principal_ids = {
    operator = data.azurerm_client_config.current.object_id
    github   = module.github_oidc.service_principal_object_id
  }
  # PR plans read state only and run with -lock=false, so no write access.
  data_reader_principal_ids = {
    plan = module.github_plan.service_principal_object_id
  }
}

resource "azurerm_role_assignment" "github_owner" {
  count                = var.grant_github_owner ? 1 : 0
  scope                = "/subscriptions/${var.subscription_id}"
  role_definition_name = "Owner"
  principal_id         = module.github_oidc.service_principal_object_id
  description          = "GitHub Actions deploys platform and domain stacks (creates role assignments)."
}
