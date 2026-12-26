variable "subscription_id" {
  description = "Target subscription id (TF_VAR_subscription_id from the AZURE_SUBSCRIPTION_ID variable)."
  type        = string
  validation {
    condition     = can(regex("^[0-9a-f-]{36}$", var.subscription_id))
    error_message = "subscription_id must be a GUID."
  }
}
variable "state_resource_group_name" {
  description = "Bootstrap resource group holding the state account (to read foundation outputs)."
  type        = string
}
variable "state_storage_account_name" {
  description = "State storage account name (to read foundation outputs)."
  type        = string
}
variable "state_container_name" {
  description = "State container name."
  type        = string
  default     = "tfstate"
}
variable "owner_principal_id" {
  description = "Entra object id of the platform owner (gets Foundry User on the project). From the OWNER_PRINCIPAL_ID GitHub variable."
  type        = string
  validation {
    condition     = can(regex("^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$", var.owner_principal_id))
    error_message = "owner_principal_id must be an object id (GUID)."
  }
}
variable "smoke_principal_id" {
  description = "Object id of the deploy identity, so post-apply smoke tests can call the models (Foundry User on the project). Empty = no grant, model smoke tests skipped. From the DEPLOY_PRINCIPAL_ID GitHub variable."
  type        = string
  default     = ""
  validation {
    condition     = var.smoke_principal_id == "" || can(regex("^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$", var.smoke_principal_id))
    error_message = "smoke_principal_id must be empty or an object id (GUID)."
  }
}
variable "deployments" {
  description = "Model deployments (inventory 2026-12-23). Versions pinned; change by PR."
  type = map(object({
    model    = string
    version  = string
    sku      = optional(string, "GlobalStandard")
    capacity = optional(number, 10)
  }))
  default = {
    "gpt-5-nano"   = { model = "gpt-5-nano", version = "2025-08-07" }
    "gpt-5-mini"   = { model = "gpt-5-mini", version = "2025-08-07" }
    "gpt-5.4-nano" = { model = "gpt-5.4-nano", version = "2026-03-17" }
  }
}
