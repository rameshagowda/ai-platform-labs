variable "gateway_id" {
  description = "AI Gateway resource id (from ai-gateway)."
  type        = string
  validation {
    condition     = can(regex("/providers/Microsoft.ApiManagement/aigateways/[^/]+$", var.gateway_id))
    error_message = "gateway_id must be an AI Gateway resource id."
  }
}
variable "provider_name" {
  description = "Name of the Foundry model provider on the gateway."
  type        = string
  default     = "foundry"
}
variable "foundry_account_id" {
  description = "Foundry (AI Services) account id that hosts the deployments."
  type        = string
  validation {
    condition     = can(regex("/providers/Microsoft.CognitiveServices/accounts/[^/]+$", var.foundry_account_id))
    error_message = "foundry_account_id must be a Foundry account resource id."
  }
}
variable "foundry_endpoint" {
  description = "Foundry account endpoint, e.g. https://<name>.cognitiveservices.azure.com/."
  type        = string
  validation {
    condition     = startswith(var.foundry_endpoint, "https://")
    error_message = "foundry_endpoint must be an https URL."
  }
}
variable "models" {
  description = "Gateway models keyed by gateway model name (letters, digits, hyphens): the Foundry deployment and its pinned version."
  type = map(object({
    deployment = string
    version    = string
    endpoints  = optional(list(string), ["/openai/v1/chat/completions", "/openai/v1/responses"])
  }))
  validation {
    condition     = length(var.models) > 0 && alltrue([for k, m in var.models : can(regex("^[a-z0-9][a-z0-9-]*$", k)) && m.version != ""])
    error_message = "At least one model; names use lowercase letters, digits and hyphens; each needs a pinned version."
  }
}
variable "aliases" {
  description = <<-EOT
    Aliases keyed by the name callers send in "model". Each lists backend models (gateway model names) with optional
    weight and priority. Optional: session_affinity_header (stick a session to one backend by this request header) or
    auto_selection (Quality, Balanced or Cost: the gateway picks the model per request).
  EOT
  type = map(object({
    backends = list(object({
      model    = string
      weight   = optional(number)
      priority = optional(number)
    }))
    session_affinity_header = optional(string)
    auto_selection          = optional(string)
  }))
  validation {
    condition     = length(var.aliases) > 0 && alltrue([for k, a in var.aliases : can(regex("^[a-z0-9][a-z0-9-]*$", k)) && length(a.backends) > 0])
    error_message = "At least one alias; names use lowercase letters, digits and hyphens; each has at least one backend."
  }
  validation {
    condition     = alltrue([for a in var.aliases : a.auto_selection == null || contains(["Quality", "Balanced", "Cost"], coalesce(a.auto_selection, "x"))])
    error_message = "auto_selection must be Quality, Balanced or Cost."
  }
  validation {
    condition     = alltrue([for a in var.aliases : !(a.auto_selection != null && a.session_affinity_header != null)])
    error_message = "An alias uses either session affinity or auto selection, not both."
  }
  validation {
    condition     = alltrue(flatten([for a in var.aliases : [for b in a.backends : coalesce(b.weight, 1) >= 1 && coalesce(b.priority, 0) >= 0]]))
    error_message = "Weights are >= 1 and priorities >= 0."
  }
  validation {
    condition     = alltrue(flatten([for a in var.aliases : [for b in a.backends : contains(keys(var.models), b.model)]]))
    error_message = "Every alias backend must be a model in var.models."
  }
}
variable "rate_limit" {
  description = "Gateway-wide requests per caller identity: count per ISO 8601 period (e.g. PT120S)."
  type = object({
    count  = number
    period = string
  })
  default = { count = 100, period = "PT120S" }
  validation {
    condition     = var.rate_limit.count >= 1 && can(regex("^PT[0-9]+[SMH]$", var.rate_limit.period))
    error_message = "rate_limit needs count >= 1 and a period like PT120S."
  }
}
variable "alias_users" {
  description = "Who may call which aliases: label => { principal_id, aliases }. Role AI Gateway Models User at alias scope only."
  type = map(object({
    principal_id = string
    aliases      = list(string)
  }))
  default = {}
  validation {
    condition     = alltrue([for u in var.alias_users : can(regex("^[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}$", u.principal_id))])
    error_message = "principal_id must be an object id (GUID)."
  }
  validation {
    condition     = alltrue(flatten([for u in var.alias_users : [for a in u.aliases : contains(keys(var.aliases), a)]]))
    error_message = "alias_users may only name aliases in var.aliases."
  }
}
