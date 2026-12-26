mock_provider "azurerm" {
  mock_data "azurerm_storage_account" {
    defaults = {
      id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-ai-labs-bootstrap/providers/Microsoft.Storage/storageAccounts/sttfailabstest1"
    }
  }
}
mock_provider "azapi" {}
mock_provider "random" {}

variables {
  subscription_id            = "00000000-0000-0000-0000-000000000000"
  state_resource_group_name  = "rg-ai-labs-bootstrap"
  state_storage_account_name = "sttfailabstest1"
  budget_contact_emails      = ["owner@example.com"]
}

run "platform_rg_tagged" {
  command = plan
  assert {
    condition     = azurerm_resource_group.platform.name == "rg-ailab-platform" && azurerm_resource_group.platform.tags["layer"] == "platform" && azurerm_resource_group.platform.tags["managed_by"] == "terraform"
    error_message = "platform RG name and tags"
  }
}

run "state_logs_go_to_log_analytics" {
  command = plan
  assert {
    condition     = endswith(azurerm_monitor_diagnostic_setting.state_blob.target_resource_id, "/blobServices/default")
    error_message = "diagnostics must target the blob service of the state account"
  }
}
