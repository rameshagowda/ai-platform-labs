mock_provider "azurerm" {
  mock_data "azurerm_resource_group" {
    defaults = {
      name     = "rg-ailab-platform"
      location = "canadaeast"
    }
  }
}
mock_provider "azapi" {}
mock_provider "random" {}

override_data {
  target = data.terraform_remote_state.foundation
  values = {
    outputs = {
      resource_group_name            = "rg-ailab-platform"
      app_insights_id                = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-ailab-platform/providers/Microsoft.Insights/components/appi-test"
      app_insights_connection_string = "InstrumentationKey=00000000-0000-0000-0000-000000000000"
    }
  }
}

variables {
  subscription_id            = "00000000-0000-0000-0000-000000000000"
  state_resource_group_name  = "rg-ai-labs-bootstrap"
  state_storage_account_name = "sttfailabstest1"
  owner_principal_id         = "00000000-0000-0000-0000-000000000001"
}

run "three_models_pinned" {
  command = plan
  assert {
    condition     = length(var.deployments) == 3 && alltrue([for d in var.deployments : d.version != ""])
    error_message = "the 3 inventory models with pinned versions"
  }
  assert {
    condition     = output.deployment_names == sort(["gpt-5-nano", "gpt-5-mini", "gpt-5.4-nano"])
    error_message = "deployment names match the inventory"
  }
}

run "rejects_bad_owner_id" {
  command = plan
  variables {
    owner_principal_id = "me"
  }
  expect_failures = [var.owner_principal_id]
}

run "rejects_bad_smoke_id" {
  command = plan
  variables {
    smoke_principal_id = "deploy"
  }
  expect_failures = [var.smoke_principal_id]
}
