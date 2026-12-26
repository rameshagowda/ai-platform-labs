variable "subscription_id" {
  description = "Target subscription id."
  type        = string
  validation {
    condition     = can(regex("^[0-9a-f-]{36}$", var.subscription_id))
    error_message = "subscription_id must be a GUID."
  }
}
variable "location" {
  description = "Azure region for bootstrap resources."
  type        = string
  default     = "canadaeast"
}
variable "resource_group_name" {
  description = "Bootstrap resource group (never torn down)."
  type        = string
  default     = "rg-ai-labs-bootstrap"
}
variable "github_repo" {
  description = "owner/repo whose workflows may deploy."
  type        = string
  default     = "rameshagowda/ai-platform-labs"
}
variable "github_ids" {
  description = "Immutable GitHub ids (public, from the GitHub API) used in the OIDC subject; repos created after 2026-07-15 get this subject format by default."
  type = object({
    owner_id = number
    repo_id  = number
  })
  default = { owner_id = 28734007, repo_id = 1508635732 }
}
variable "github_environments" {
  description = "GitHub environments trusted for OIDC. Protect 'platform' with a required reviewer."
  type        = set(string)
  default     = ["platform", "domain"]
}
variable "grant_github_owner" {
  description = "Give the GitHub identity Owner on the subscription (needed to create role assignments). Lab trade-off."
  type        = bool
  default     = true
}
variable "tags" {
  description = "Extra tags."
  type        = map(string)
  default     = {}
}
