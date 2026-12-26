variable "gateway_id" {
  description = "AI Gateway resource id (from ai-gateway)."
  type        = string
  validation {
    condition     = can(regex("/providers/Microsoft.ApiManagement/aigateways/[^/]+$", var.gateway_id))
    error_message = "gateway_id must be an AI Gateway resource id."
  }
}
variable "gateway_principal_id" {
  description = "Gateway identity principal id; gets Monitoring Metrics Publisher on the App Insights Data Collection Rule only."
  type        = string
}
variable "app_insights_id" {
  description = "Application Insights component id. It must have OTLP ingestion on (foundation sets AzureMonitorWorkspaceIngestionMode)."
  type        = string
  validation {
    condition     = can(regex("/providers/Microsoft.Insights/components/[^/]+$", var.app_insights_id))
    error_message = "app_insights_id must be an Application Insights component id."
  }
}
variable "exporter_name" {
  description = "Telemetry exporter name."
  type        = string
  default     = "appinsights"
}
variable "claim_attributes" {
  description = "Token claims added to telemetry, and on which signals. Default as built: tid and oid everywhere, appid and azp on logs and traces."
  type = list(object({
    claim   = string
    signals = list(string)
  }))
  default = [
    { claim = "tid", signals = ["logs", "traces", "metrics"] },
    { claim = "oid", signals = ["logs", "traces", "metrics"] },
    { claim = "appid", signals = ["logs", "traces"] },
    { claim = "azp", signals = ["logs", "traces"] },
  ]
  validation {
    condition     = alltrue(flatten([for a in var.claim_attributes : [for s in a.signals : contains(["logs", "traces", "metrics"], s)]]))
    error_message = "signals are logs, traces or metrics."
  }
}
