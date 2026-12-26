mock_provider "azurerm" {
  mock_data "azurerm_resource_group" {
    defaults = {
      id       = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-ailab-platform"
      name     = "rg-ailab-platform"
      location = "canadaeast"
    }
  }
}
mock_provider "azapi" {
  mock_data "azapi_resource" {
    defaults = {
      output = {
        metrics_endpoint = "https://dce.metrics.ingest.monitor.azure.com/m"
        logs_endpoint    = "https://dce.ingest.monitor.azure.com/l"
        traces_endpoint  = "https://dce.ingest.monitor.azure.com/t"
        dcr_id           = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-m/providers/Microsoft.Insights/dataCollectionRules/dcr-1"
      }
    }
  }
}
mock_provider "random" {}

override_data {
  target = data.terraform_remote_state.foundation
  values = {
    outputs = {
      resource_group_name = "rg-ailab-platform"
      app_insights_id     = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-ailab-platform/providers/Microsoft.Insights/components/appi-test"
    }
  }
}

override_data {
  target = data.terraform_remote_state.foundry
  values = {
    outputs = {
      account_id       = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-ailab-platform/providers/Microsoft.CognitiveServices/accounts/foundry-ailab-test1"
      endpoint         = "https://foundry-ailab-test1.cognitiveservices.azure.com/"
      deployment_names = ["gpt-5-mini", "gpt-5-nano", "gpt-5.4-nano"]
    }
  }
}

override_module {
  target = module.gateway
  outputs = {
    id           = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-ailab-platform/providers/Microsoft.ApiManagement/aigateways/aigw-ailab-test1"
    name         = "aigw-ailab-test1"
    principal_id = "00000000-0000-0000-0000-000000000009"
  }
}

variables {
  subscription_id            = "00000000-0000-0000-0000-000000000000"
  state_resource_group_name  = "rg-ai-labs-bootstrap"
  state_storage_account_name = "sttfailabstest1"
  owner_principal_id         = "00000000-0000-0000-0000-000000000001"
}

run "five_lab_aliases_for_owner" {
  command = plan
  assert {
    condition     = sort(keys(var.aliases)) == sort(["fast", "careful", "summarize", "llm-router", "auto"])
    error_message = "the 5 Lab 1a aliases"
  }
  assert {
    condition     = length(module.models.alias_ids) == 5
    error_message = "all 5 aliases created"
  }
}

run "models_match_foundry" {
  command = plan
  assert {
    condition     = alltrue([for m in var.models : contains(["gpt-5-mini", "gpt-5-nano", "gpt-5.4-nano"], m.deployment)])
    error_message = "gateway models map to the foundry deployments"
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
