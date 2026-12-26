# GitHub Actions -> Azure with OpenID Connect. No client secret or certificate is ever created.

locals {
  owner = split("/", var.github_repo)[0]
  repo  = split("/", var.github_repo)[1]
  # Immutable subject (ids survive a rename, so a recycled name can't get a token).
  subject_repo = var.github_ids == null ? var.github_repo : "${local.owner}@${var.github_ids.owner_id}/${local.repo}@${var.github_ids.repo_id}"
}

resource "azuread_application" "this" {
  display_name     = var.display_name
  owners           = var.owner_object_ids
  sign_in_audience = "AzureADMyOrg"
}

resource "azuread_service_principal" "this" {
  client_id = azuread_application.this.client_id
  owners    = var.owner_object_ids
}

resource "azuread_application_federated_identity_credential" "environment" {
  for_each       = var.github_environments
  application_id = azuread_application.this.id
  display_name   = "github-env-${each.key}"
  description    = "GitHub Actions, ${var.github_repo}, environment ${each.key}"
  audiences      = ["api://AzureADTokenExchange"]
  issuer         = "https://token.actions.githubusercontent.com"
  subject        = "repo:${local.subject_repo}:environment:${each.key}"
}
