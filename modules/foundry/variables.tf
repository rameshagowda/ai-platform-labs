variable "name" {
  description = "Foundry (AI Services) account name; also its custom subdomain (globally unique)."
  type        = string
  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{1,62}[a-z0-9]$", var.name))
    error_message = "name must be 3-64 chars: lowercase letters, digits, hyphens; no leading/trailing hyphen."
  }
}
variable "project_name" {
  description = "Foundry project name."
  type        = string
  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{1,62}[a-z0-9]$", var.project_name))
    error_message = "project_name must be 3-64 chars: lowercase letters, digits, hyphens."
  }
}
variable "resource_group_name" {
  description = "Resource group for the account."
  type        = string
}
variable "location" {
  description = "Azure region (must offer the deployments' models)."
  type        = string
}
variable "deployments" {
  description = "Model deployments keyed by deployment name. Version is pinned; upgrades come by PR."
  type = map(object({
    model    = string
    version  = string
    sku      = optional(string, "GlobalStandard")
    capacity = optional(number, 10)
  }))
  validation {
    condition     = length(var.deployments) > 0 && alltrue([for d in var.deployments : d.version != "" && d.capacity >= 1])
    error_message = "At least one deployment; each needs a pinned version and capacity >= 1."
  }
}
variable "content_filter" {
  description = "Content filter (RAI policy) applied to every deployment."
  type        = string
  default     = "Microsoft.DefaultV2"
}
variable "app_insights_id" {
  description = "Application Insights resource id connected to the project for agent traces."
  type        = string
}
variable "app_insights_connection_string" {
  description = "Application Insights connection string (metadata of the project connection; Foundry requires it)."
  type        = string
  sensitive   = true
}
variable "project_role_assignments" {
  description = "Data-plane roles on the project: label => { principal_id, role }. Least privilege, project scope only."
  type = map(object({
    principal_id = string
    role         = string
  }))
  default = {}
  validation {
    condition     = alltrue([for r in var.project_role_assignments : !contains(["Owner", "Contributor", "Foundry Owner", "Azure AI Owner"], r.role)])
    error_message = "Owner-level roles are not granted on the project from here."
  }
}
variable "tags" {
  description = "Tags applied to every resource. Must include project."
  type        = map(string)
  validation {
    condition     = contains(keys(var.tags), "project")
    error_message = "tags must include a 'project' key."
  }
}
