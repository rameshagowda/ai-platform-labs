# Log Analytics + workspace-based Application Insights with OTLP ingestion enabled.
# Pattern from Microsoft's AI Gateway lab 21 (MIT): azurerm has no OTLP ingestion setting yet,
# so the App Insights component goes through azapi.
resource "azurerm_log_analytics_workspace" "this" {
  name                           = var.workspace_name
  resource_group_name            = var.resource_group_name
  location                       = var.location
  sku                            = "PerGB2018"
  retention_in_days              = var.retention_in_days
  daily_quota_gb                 = var.daily_quota_gb
  internet_ingestion_access_type = "Enabled" # senders are public PaaS (gateway, agents, apps); no private link in the lab
  internet_query_access_type     = "Enabled"
  tags                           = var.tags
}

resource "azapi_resource" "app_insights" {
  type      = "Microsoft.Insights/components@2020-02-02"
  name      = var.app_insights_name
  parent_id = var.resource_group_id
  location  = var.location
  tags      = var.tags

  body = {
    kind = "web"
    properties = {
      Application_Type                   = "web"
      WorkspaceResourceId                = azurerm_log_analytics_workspace.this.id
      IngestionMode                      = "LogAnalytics"
      DisableLocalAuth                   = var.disable_local_auth
      AzureMonitorWorkspaceIngestionMode = "Enabled" # OTLP ingestion, needed by the AI Gateway telemetry exporter (004)
    }
  }

  response_export_values    = ["properties.ConnectionString", "properties.InstrumentationKey"]
  schema_validation_enabled = false # AzureMonitorWorkspaceIngestionMode is newer than the published schema
}
