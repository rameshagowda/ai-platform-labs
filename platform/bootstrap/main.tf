# Bootstrap: created ONCE, never torn down. Holds Terraform state and the GitHub OIDC identity
# that platform-up / platform-down / domain-deploy workflows use. Run locally with `az login`.
terraform {
  required_version = ">= 1.9"
  required_providers {
    azurerm = { source = "hashicorp/azurerm", version = "~> 5.12" } # pin matches Microsoft AI Gateway lab 21
    azuread = { source = "hashicorp/azuread", version = "~> 3.0" }  # version unverified, check `terraform init`
    random  = { source = "hashicorp/random", version = "~> 3.6" }
  }
  # Local state for bootstrap only (tiny, re-creatable). Everything else uses the remote backend made here.
}

provider "azurerm" {
  features {}
  subscription_id     = var.subscription_id
  storage_use_azuread = true # shared keys are disabled on the state account, so use Entra for blob calls
}
provider "azuread" {}

data "azurerm_client_config" "me" {}

locals {
  tags = { project = "ailab1", layer = "bootstrap" }
}

resource "azurerm_resource_group" "bootstrap" {
  name     = var.resource_group_name
  location = var.location
  tags     = local.tags
}

resource "random_string" "sfx" {
  length  = 5
  upper   = false
  special = false
}

resource "azurerm_storage_account" "tfstate" {
  name                            = "sttfailabs${random_string.sfx.result}"
  resource_group_name             = azurerm_resource_group.bootstrap.name
  location                        = azurerm_resource_group.bootstrap.location
  account_tier                    = "Standard"
  account_replication_type        = "LRS"
  min_tls_version                 = "TLS1_2"
  shared_access_key_enabled       = false # Entra-only state access (backend uses use_azuread_auth = true)
  allow_nested_items_to_be_public = false
  blob_properties {
    versioning_enabled = true
    delete_retention_policy { days = 14 }
  }
  tags = local.tags
}

resource "azurerm_storage_container" "tfstate" {
  name                  = "tfstate"
  storage_account_id    = azurerm_storage_account.tfstate.id
  container_access_type = "private"
}

# You (the human operator) need data-plane access to state too.
resource "azurerm_role_assignment" "me_state" {
  scope                = azurerm_storage_account.tfstate.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = data.azurerm_client_config.me.object_id
}

# GitHub Actions identity: app registration + federated credentials (no client secret, ever).
resource "azuread_application" "github" {
  display_name = "ailabs-github-oidc"
  owners       = [data.azurerm_client_config.me.object_id]
}

resource "azuread_service_principal" "github" {
  client_id = azuread_application.github.client_id
  owners    = [data.azurerm_client_config.me.object_id]
}

resource "azuread_application_federated_identity_credential" "env" {
  for_each       = toset(var.github_environments)
  application_id = azuread_application.github.id
  display_name   = "gh-${each.key}"
  audiences      = ["api://AzureADTokenExchange"]
  issuer         = "https://token.actions.githubusercontent.com"
  subject        = "repo:${var.github_repo}:environment:${each.key}"
}

resource "azurerm_role_assignment" "github_state" {
  scope                = azurerm_storage_account.tfstate.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = azuread_service_principal.github.object_id
}

# Owner at subscription: the workflows create resource groups and role assignments (gateway MI -> Foundry,
# agent identities -> aliases/tool servers). Lab trade-off; a real org would use a custom role or RBAC Admin
# with conditions. Set grant_github_owner = false to assign it yourself.
resource "azurerm_role_assignment" "github_owner" {
  count                = var.grant_github_owner ? 1 : 0
  scope                = "/subscriptions/${var.subscription_id}"
  role_definition_name = "Owner"
  principal_id         = azuread_service_principal.github.object_id
}
