variable "subscription_id" {
  description = "Target subscription id (TF_VAR_subscription_id from the AZURE_SUBSCRIPTION_ID variable)."
  type        = string
  validation {
    condition     = can(regex("^[0-9a-f-]{36}$", var.subscription_id))
    error_message = "subscription_id must be a GUID."
  }
}
variable "state_resource_group_name" {
  description = "Bootstrap resource group holding the state account (to read foundation and foundry outputs)."
  type        = string
}
variable "state_storage_account_name" {
  description = "State storage account name (to read foundation and foundry outputs)."
  type        = string
}
variable "state_container_name" {
  description = "State container name."
  type        = string
  default     = "tfstate"
}
variable "owner_principal_id" {
  description = "Entra object id of the platform owner (gets AI Gateway Models User on every alias). From the OWNER_PRINCIPAL_ID GitHub variable."
  type        = string
  validation {
    condition     = can(regex("^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$", var.owner_principal_id))
    error_message = "owner_principal_id must be an object id (GUID)."
  }
}
variable "smoke_principal_id" {
  description = "Object id of the deploy identity, so post-apply smoke tests can call each alias. Empty = no grant, alias calls skipped. From the DEPLOY_PRINCIPAL_ID GitHub variable."
  type        = string
  default     = ""
  validation {
    condition     = var.smoke_principal_id == "" || can(regex("^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$", var.smoke_principal_id))
    error_message = "smoke_principal_id must be empty or an object id (GUID)."
  }
}
variable "models" {
  description = "Gateway models (inventory 2026-12-23): gateway name => Foundry deployment and pinned version. Must match the foundry stack."
  type = map(object({
    deployment = string
    version    = string
  }))
  default = {
    "gpt-5-nano"   = { deployment = "gpt-5-nano", version = "2025-08-07" }
    "gpt-5-mini"   = { deployment = "gpt-5-mini", version = "2025-08-07" }
    "gpt-5-4-nano" = { deployment = "gpt-5.4-nano", version = "2026-03-17" }
  }
}
variable "aliases" {
  description = "Aliases as built in Lab 1a (inventory 2026-12-23). See modules/ai-gateway-models for the fields."
  type = map(object({
    backends = list(object({
      model    = string
      weight   = optional(number)
      priority = optional(number)
    }))
    session_affinity_header = optional(string)
    auto_selection          = optional(string)
  }))
  default = {
    fast      = { backends = [{ model = "gpt-5-nano" }] }
    careful   = { backends = [{ model = "gpt-5-mini" }] }
    summarize = { backends = [{ model = "gpt-5-4-nano" }] }
    llm-router = {
      backends = [
        { model = "gpt-5-4-nano", weight = 1, priority = 0 },
        { model = "gpt-5-mini", weight = 1, priority = 0 },
        { model = "gpt-5-nano", weight = 1, priority = 0 },
      ]
      session_affinity_header = "session-id"
    }
    auto = {
      backends = [
        { model = "gpt-5-mini", weight = 1, priority = 0 },
        { model = "gpt-5-nano", weight = 1, priority = 0 },
      ]
      auto_selection = "Quality"
    }
  }
}
