variable "display_name" {
  description = "Entra app registration display name."
  type        = string
}
variable "github_repo" {
  description = "owner/repo allowed to sign in."
  type        = string
  validation {
    condition     = can(regex("^[A-Za-z0-9_.-]+/[A-Za-z0-9_.-]+$", var.github_repo))
    error_message = "github_repo must be owner/repo."
  }
}
variable "github_environments" {
  description = "GitHub environments that may get a token. Only environment-scoped subjects are trusted (no branch or PR subjects)."
  type        = set(string)
  validation {
    condition     = length(var.github_environments) > 0
    error_message = "At least one environment is required."
  }
}
variable "owner_object_ids" {
  description = "Entra object ids that own the app registration."
  type        = list(string)
}
