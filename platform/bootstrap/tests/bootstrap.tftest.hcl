# Unit tests: run with `terraform test` (no Azure calls; providers are mocked).
mock_provider "azurerm" {
  mock_data "azurerm_client_config" {
    defaults = {
      object_id = "11111111-1111-1111-1111-111111111111"
      tenant_id = "22222222-2222-2222-2222-222222222222"
    }
  }
}
mock_provider "azuread" {}
mock_provider "random" {}

variables {
  subscription_id = "00000000-0000-0000-0000-000000000000"
}

run "tags_are_enforced" {
  command = plan
  assert {
    condition     = azurerm_resource_group.bootstrap.tags["project"] == "ailab1" && azurerm_resource_group.bootstrap.tags["layer"] == "bootstrap"
    error_message = "resource group must carry project=ailab1 and layer=bootstrap"
  }
}

run "oidc_trusts_only_environments" {
  command = plan
  assert {
    condition = alltrue([
      for s in module.github_oidc.subjects : startswith(s, "repo:rameshagowda@28734007/ai-platform-labs@1508635732:environment:")
    ])
    error_message = "OIDC subjects must be environment-scoped to this repo only"
  }
}

run "owner_grant_can_be_disabled" {
  command = plan
  variables {
    grant_github_owner = false
  }
  assert {
    condition     = length(azurerm_role_assignment.github_owner) == 0
    error_message = "grant_github_owner=false must not create the Owner assignment"
  }
}

run "rejects_bad_subscription_id" {
  command = plan
  variables {
    subscription_id = "not-a-guid"
  }
  expect_failures = [var.subscription_id]
}

run "plan_identity_is_read_only" {
  command = plan
  assert {
    condition     = azurerm_role_assignment.plan_reader.role_definition_name == "Reader"
    error_message = "the PR plan identity must only be Reader"
  }
  assert {
    condition     = alltrue([for s in module.github_plan.subjects : s == "repo:rameshagowda@28734007/ai-platform-labs@1508635732:environment:plan"])
    error_message = "the plan identity must trust only the plan environment"
  }
  assert {
    condition     = module.state.data_roles["plan"] == "Storage Blob Data Reader"
    error_message = "the plan identity must only read Terraform state"
  }
}
