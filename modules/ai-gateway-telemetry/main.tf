# Gateway telemetry to Application Insights over OpenTelemetry, signed in with the gateway identity. Payload capture is
# off: who called which model or tool is recorded, prompts and responses are not.
#
# Microsoft's reference waits for the OTLP endpoints with a local-exec running az. Not needed here: the component comes
# from the foundation stack, applied earlier, so a read at plan time finds them, and the plan shows the real values.
data "azapi_resource" "app_insights" {
  type        = "Microsoft.Insights/components@2020-02-02"
  resource_id = var.app_insights_id

  response_export_values = {
    metrics_endpoint = "properties.OTLPMetricsEndpoint"
    logs_endpoint    = "properties.OTLPLogsEndpoint"
    traces_endpoint  = "properties.OTLPTracesEndpoint"
    dcr_id           = "properties.DataCollectionRuleResourceId"
  }

  lifecycle {
    postcondition {
      condition     = alltrue([for f in ["metrics_endpoint", "logs_endpoint", "traces_endpoint", "dcr_id"] : try(length(self.output[f]) > 0, false)])
      error_message = "Application Insights has no OTLP endpoints or Data Collection Rule yet. Check OTLP ingestion is on (foundation), wait a few minutes, then plan again."
    }
  }
}

# The exporter writes with the gateway identity: Monitoring Metrics Publisher on the component's rule, nothing wider.
resource "azurerm_role_assignment" "metrics_publisher" {
  scope                = data.azapi_resource.app_insights.output.dcr_id
  role_definition_name = "Monitoring Metrics Publisher"
  principal_id         = var.gateway_principal_id
  principal_type       = "ServicePrincipal"
  description          = "AI Gateway telemetry export"
}

resource "azapi_resource" "exporter" {
  type      = "Microsoft.ApiManagement/aigateways/workspaces/telemetryExporters@2026-11-01"
  name      = var.exporter_name
  parent_id = "${var.gateway_id}/workspaces/default"

  body = {
    properties = {
      telemetryExporterType = "OpenTelemetry"
      payloadCapture        = false # never record prompt or response bodies
      openTelemetry = {
        metricsEndpoint = { url = data.azapi_resource.app_insights.output.metrics_endpoint }
        logsEndpoint    = { url = data.azapi_resource.app_insights.output.logs_endpoint }
        tracesEndpoint  = { url = data.azapi_resource.app_insights.output.traces_endpoint }
      }
      authentication = { managedIdentity = { resource = "https://monitor.azure.com" } }
      telemetry = {
        attributes = [for a in var.claim_attributes : { signals = a.signals, source = { kind = "claims", value = a.claim } }]
      }
    }
  }

  schema_validation_enabled = false
  depends_on                = [azurerm_role_assignment.metrics_publisher]
}
