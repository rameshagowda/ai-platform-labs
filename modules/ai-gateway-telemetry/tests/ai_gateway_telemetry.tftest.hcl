mock_provider "azurerm" {}
mock_provider "azapi" {
  mock_data "azapi_resource" {
    defaults = {
      output = {
        metrics_endpoint = "https://dce.metrics.ingest.monitor.azure.com/dataCollectionRules/dcr-1/streams/Microsoft-OtelMetrics/otlp/v1/metrics"
        logs_endpoint    = "https://dce.ingest.monitor.azure.com/dataCollectionRules/dcr-1/streams/Microsoft-OTLP-Logs/otlp/v1/logs"
        traces_endpoint  = "https://dce.ingest.monitor.azure.com/dataCollectionRules/dcr-1/streams/Microsoft-OTLP-Traces/otlp/v1/traces"
        dcr_id           = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-managed/providers/Microsoft.Insights/dataCollectionRules/dcr-1"
      }
    }
  }
}

variables {
  gateway_id           = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.ApiManagement/aigateways/aigw-test"
  gateway_principal_id = "00000000-0000-0000-0000-000000000009"
  app_insights_id      = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.Insights/components/appi-test"
}

run "no_payload_capture" {
  command = plan
  assert {
    condition     = azapi_resource.exporter.body.properties.payloadCapture == false
    error_message = "prompt and response bodies must never be exported"
  }
  assert {
    condition     = azapi_resource.exporter.body.properties.authentication.managedIdentity.resource == "https://monitor.azure.com"
    error_message = "exporter signs in with the gateway identity"
  }
}

run "claims_as_built" {
  command = plan
  assert {
    condition     = [for a in azapi_resource.exporter.body.properties.telemetry.attributes : a.source.value] == ["tid", "oid", "appid", "azp"]
    error_message = "tid, oid, appid, azp claims"
  }
}

run "publisher_on_rule_only" {
  command = plan
  assert {
    condition     = azurerm_role_assignment.metrics_publisher.role_definition_name == "Monitoring Metrics Publisher" && endswith(azurerm_role_assignment.metrics_publisher.scope, "/dataCollectionRules/dcr-1")
    error_message = "Metrics Publisher at Data Collection Rule scope"
  }
}

run "rejects_bad_signal" {
  command = plan
  variables {
    claim_attributes = [{ claim = "oid", signals = ["events"] }]
  }
  expect_failures = [var.claim_attributes]
}

run "rejects_bad_app_insights_id" {
  command = plan
  variables {
    app_insights_id = "/subscriptions/00000000-0000-0000-0000-000000000000"
  }
  expect_failures = [var.app_insights_id]
}
