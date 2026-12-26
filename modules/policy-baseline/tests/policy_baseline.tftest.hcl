mock_provider "azurerm" {}

variables {
  subscription_id = "00000000-0000-0000-0000-000000000000"
}

run "audit_by_default" {
  command = plan
  assert {
    condition     = length(azurerm_subscription_policy_assignment.this) == 4
    error_message = "expected 4 assignments"
  }
  assert {
    condition     = jsondecode(azurerm_subscription_policy_assignment.this["ai_services_no_keys"].parameters).effect.value == "Audit"
    error_message = "default mode must be Audit"
  }
  assert {
    condition     = azurerm_subscription_policy_assignment.this["rg_require_tag"].enforce == false
    error_message = "deny-only tag rule must not block in Audit mode"
  }
}

run "deny_mode_blocks" {
  command = plan
  variables {
    mode = "Deny"
  }
  assert {
    condition     = jsondecode(azurerm_subscription_policy_assignment.this["storage_no_shared_key"].parameters).effect.value == "Deny" && azurerm_subscription_policy_assignment.this["rg_require_tag"].enforce == true
    error_message = "Deny mode must reach every rule"
  }
}

run "rejects_unknown_mode" {
  command = plan
  variables {
    mode = "Block"
  }
  expect_failures = [var.mode]
}
