mock_provider "azurerm" {}
mock_provider "azapi" {}

variables {
  name                = "aigw-ailab-test1"
  resource_group_id   = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test"
  location            = "canadaeast"
  foundry_account_ids = ["/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.CognitiveServices/accounts/foundry-test"]
  tags                = { project = "ailab1" }
}

run "entra_only_gateway" {
  command = plan
  assert {
    condition     = azapi_resource.gateway.body.properties.disableLocalAuth == true
    error_message = "key access must be off"
  }
  assert {
    condition     = azapi_resource.gateway.identity[0].type == "SystemAssigned"
    error_message = "the gateway needs its own identity to call Foundry"
  }
}

run "foundry_user_only_on_given_accounts" {
  command = plan
  assert {
    condition     = length(azurerm_role_assignment.foundry_user) == 1 && alltrue([for r in azurerm_role_assignment.foundry_user : r.role_definition_name == "Foundry User" && r.scope == var.foundry_account_ids[0]])
    error_message = "Foundry User at account scope only"
  }
}

run "outputs_base_url" {
  command = apply
  override_resource {
    target = azapi_resource.gateway
    values = {
      output   = { properties = { frontend = { defaultHostname = "aigw-test.canadaeast-01.ai.gateway.azure.com" } } }
      identity = { type = "SystemAssigned", principal_id = "00000000-0000-0000-0000-000000000009" }
    }
  }
  assert {
    condition     = output.models_base_url == "https://aigw-test.canadaeast-01.ai.gateway.azure.com/default/models/openai/v1"
    error_message = "models base URL built from the hostname"
  }
}

run "rejects_bad_name" {
  command = plan
  variables {
    name = "AIGW_1"
  }
  expect_failures = [var.name]
}

run "rejects_non_foundry_scope" {
  command = plan
  variables {
    foundry_account_ids = ["/subscriptions/00000000-0000-0000-0000-000000000000"]
  }
  expect_failures = [var.foundry_account_ids]
}

run "requires_project_tag" {
  command = plan
  variables {
    tags = { layer = "platform" }
  }
  expect_failures = [var.tags]
}
