variable "resource_group_name" {
  description = "Resource group for the monitoring resources."
  type        = string
}
variable "resource_group_id" {
  description = "Resource id of the same resource group (parent for the azapi resource)."
  type        = string
}
variable "location" {
  description = "Azure region."
  type        = string
}
variable "workspace_name" {
  description = "Log Analytics workspace name."
  type        = string
}
variable "app_insights_name" {
  description = "Application Insights component name."
  type        = string
}
variable "retention_in_days" {
  description = "Log Analytics retention in days (30 is the included minimum)."
  type        = number
  default     = 30
  validation {
    condition     = var.retention_in_days >= 30 && var.retention_in_days <= 730
    error_message = "retention_in_days must be 30-730."
  }
}
variable "daily_quota_gb" {
  description = "Log Analytics daily ingestion cap in GB (-1 = no cap). Cost guard for a lab."
  type        = number
  default     = 1
  validation {
    condition     = var.daily_quota_gb == -1 || var.daily_quota_gb >= 0.023
    error_message = "daily_quota_gb must be -1 (no cap) or >= 0.023."
  }
}
variable "disable_local_auth" {
  description = "Require Entra auth for telemetry ingestion (no instrumentation-key-only writes). Turn on once every sender uses a managed identity."
  type        = bool
  default     = false
}
variable "tags" {
  description = "Tags applied to every resource. Must include project."
  type        = map(string)
  validation {
    condition     = contains(keys(var.tags), "project")
    error_message = "tags must include a 'project' key."
  }
}
