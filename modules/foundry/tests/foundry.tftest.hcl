mock_provider "azurerm" {}
mock_provider "azapi" {}

variables {
  name                           = "foundry-test-abcde"
  project_name                   = "waterdown-test"
  resource_group_name            = "rg-test"
  location                       = "canadaeast"
  app_insights_id                = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Insights/components/appi-test"
  app_insights_connection_string = "InstrumentationKey=00000000-0000-0000-0000-000000000000"
  deployments = {
    "gpt-5-nano" = { model = "gpt-5-nano", version = "2025-08-07" }
  }
  project_role_assignments = {
    owner = { principal_id = "00000000-0000-0000-0000-000000000001", role = "Foundry User" }
  }
  tags = { project = "ailab1" }
}

run "entra_only_account" {
  command = plan
  assert {
    condition     = azurerm_cognitive_account.this.local_auth_enabled == false
    error_message = "local auth (API keys) must be off"
  }
  assert {
    condition     = azurerm_cognitive_account.this.custom_subdomain_name == "foundry-test-abcde" && azurerm_cognitive_account.this.kind == "AIServices"
    error_message = "AI Services account with a custom subdomain (needed for Entra)"
  }
  assert {
    condition     = azurerm_cognitive_account.this.project_management_enabled == true
    error_message = "project management must be enabled"
  }
}

run "deployments_pinned" {
  command = plan
  assert {
    condition     = azurerm_cognitive_deployment.this["gpt-5-nano"].version_upgrade_option == "NoAutoUpgrade" && azurerm_cognitive_deployment.this["gpt-5-nano"].model[0].version == "2025-08-07"
    error_message = "model version pinned, no auto-upgrade"
  }
  assert {
    condition     = azurerm_cognitive_deployment.this["gpt-5-nano"].rai_policy_name == "Microsoft.DefaultV2" && azurerm_cognitive_deployment.this["gpt-5-nano"].sku[0].capacity == 10
    error_message = "default content filter and capacity"
  }
}

run "connection_uses_project_identity" {
  command = plan
  assert {
    condition     = azapi_resource.app_insights_connection.body.properties.authType == "ProjectManagedIdentity" && azapi_resource.app_insights_connection.body.properties.category == "AppInsights"
    error_message = "App Insights connection must use the project managed identity"
  }
}

run "roles_at_project_scope" {
  command = plan
  assert {
    condition     = azurerm_role_assignment.project["owner"].role_definition_name == "Foundry User"
    error_message = "owner gets Foundry User"
  }
}

run "rejects_owner_role" {
  command = plan
  variables {
    project_role_assignments = { x = { principal_id = "00000000-0000-0000-0000-000000000001", role = "Owner" } }
  }
  expect_failures = [var.project_role_assignments]
}

run "rejects_empty_deployments" {
  command = plan
  variables {
    deployments = {}
  }
  expect_failures = [var.deployments]
}

run "rejects_bad_name" {
  command = plan
  variables {
    name = "Bad_Name"
  }
  expect_failures = [var.name]
}
