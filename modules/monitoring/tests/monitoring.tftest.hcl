mock_provider "azurerm" {}
mock_provider "azapi" {}

variables {
  resource_group_name = "rg-test"
  resource_group_id   = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test"
  location            = "canadaeast"
  workspace_name      = "log-test"
  app_insights_name   = "appi-test"
  tags                = { project = "ailab1" }
}

run "workspace_based_with_otlp" {
  command = plan
  assert {
    condition     = azapi_resource.app_insights.body.properties.AzureMonitorWorkspaceIngestionMode == "Enabled"
    error_message = "OTLP ingestion must be on for the gateway exporter"
  }
  assert {
    condition     = azapi_resource.app_insights.body.properties.IngestionMode == "LogAnalytics"
    error_message = "App Insights must be workspace-based"
  }
  assert {
    condition     = azurerm_log_analytics_workspace.this.retention_in_days == 30 && azurerm_log_analytics_workspace.this.daily_quota_gb == 1
    error_message = "lab defaults: 30-day retention, 1 GB/day cap"
  }
}

run "entra_only_ingestion_switch" {
  command = plan
  variables {
    disable_local_auth = true
  }
  assert {
    condition     = azapi_resource.app_insights.body.properties.DisableLocalAuth == true
    error_message = "disable_local_auth must reach the component"
  }
}

run "rejects_short_retention" {
  command = plan
  variables {
    retention_in_days = 7
  }
  expect_failures = [var.retention_in_days]
}
