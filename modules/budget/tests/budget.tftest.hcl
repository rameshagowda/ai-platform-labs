mock_provider "azurerm" {}

variables {
  subscription_id = "00000000-0000-0000-0000-000000000000"
  contact_emails  = ["owner@example.com"]
}

run "three_alerts_on_actual_spend" {
  command = plan
  assert {
    condition     = length(azurerm_consumption_budget_subscription.this.notification) == 3
    error_message = "expected 3 notifications"
  }
  assert {
    condition     = alltrue([for n in azurerm_consumption_budget_subscription.this.notification : n.threshold_type == "Actual"])
    error_message = "alerts must be on actual spend"
  }
}

run "rejects_mid_month_start" {
  command = plan
  variables {
    start_date = "2026-12-15T00:00:00Z"
  }
  expect_failures = [var.start_date]
}

run "requires_a_contact" {
  command = plan
  variables {
    contact_emails = []
  }
  expect_failures = [var.contact_emails]
}
