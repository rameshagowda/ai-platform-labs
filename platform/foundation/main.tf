# Foundation: platform resource group, monitoring, policy baseline, budget, state-account logs.
locals {
  tags = { project = "ailab1", layer = "platform", managed_by = "terraform" }
}

resource "random_string" "suffix" {
  length  = 5
  upper   = false
  special = false
}

resource "azurerm_resource_group" "platform" {
  name     = var.resource_group_name
  location = var.location
  tags     = local.tags
}

module "monitoring" {
  source              = "../../modules/monitoring"
  resource_group_name = azurerm_resource_group.platform.name
  resource_group_id   = azurerm_resource_group.platform.id
  location            = var.location
  workspace_name      = "log-ailab-platform-${random_string.suffix.result}"
  app_insights_name   = "appi-ailab-platform-${random_string.suffix.result}"
  tags                = local.tags
}

module "policy" {
  source          = "../../modules/policy-baseline"
  subscription_id = var.subscription_id
  mode            = var.policy_mode
}

module "budget" {
  source          = "../../modules/budget"
  subscription_id = var.subscription_id
  amount          = var.budget_amount
  contact_emails  = var.budget_contact_emails
}

# Ship the state account's blob logs to Log Analytics (follow-up to Trivy AZU-0057 in bootstrap).
data "azurerm_storage_account" "state" {
  name                = var.state_storage_account_name
  resource_group_name = var.state_resource_group_name
}

resource "azurerm_monitor_diagnostic_setting" "state_blob" {
  name                       = "to-log-analytics"
  target_resource_id         = "${data.azurerm_storage_account.state.id}/blobServices/default"
  log_analytics_workspace_id = module.monitoring.workspace_id

  enabled_log {
    category = "StorageRead"
  }
  enabled_log {
    category = "StorageWrite"
  }
  enabled_log {
    category = "StorageDelete"
  }
}
