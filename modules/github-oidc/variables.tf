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
variable "github_ids" {
  description = "Immutable GitHub owner and repository ids. Required for repos created after 2026-07-15 (or renamed/transferred), whose OIDC sub claim is repo:<owner>@<owner_id>/<repo>@<repo_id>:...; null keeps the legacy repo:<owner>/<repo>:... format."
  type = object({
    owner_id = number
    repo_id  = number
  })
  default = null
  validation {
    condition     = var.github_ids == null || (try(var.github_ids.owner_id, 0) > 0 && try(var.github_ids.repo_id, 0) > 0)
    error_message = "github_ids.owner_id and repo_id must be positive GitHub ids."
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
