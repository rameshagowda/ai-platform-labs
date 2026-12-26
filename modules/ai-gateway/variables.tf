variable "name" {
  description = "AI Gateway name (part of its hostname)."
  type        = string
  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,48}[a-z0-9]$", var.name))
    error_message = "name must be 3-50 chars: lowercase letters, digits, hyphens; start with a letter."
  }
}
variable "resource_group_id" {
  description = "Resource id of the resource group that holds the gateway."
  type        = string
  validation {
    condition     = can(regex("^/subscriptions/[^/]+/resourceGroups/[^/]+$", var.resource_group_id))
    error_message = "resource_group_id must be a resource group resource id."
  }
}
variable "location" {
  description = "Azure region of the gateway."
  type        = string
}
variable "foundry_account_ids" {
  description = "Foundry (AI Services) account ids the gateway's identity may call. It gets Foundry User on each, nothing wider."
  type        = list(string)
  validation {
    condition     = length(var.foundry_account_ids) > 0 && alltrue([for id in var.foundry_account_ids : can(regex("/providers/Microsoft.CognitiveServices/accounts/[^/]+$", id))])
    error_message = "At least one Foundry account id (…/providers/Microsoft.CognitiveServices/accounts/<name>)."
  }
}
variable "tags" {
  description = "Tags applied to the gateway. Must include project."
  type        = map(string)
  validation {
    condition     = contains(keys(var.tags), "project")
    error_message = "tags must include a 'project' key."
  }
}
