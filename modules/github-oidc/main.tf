# GitHub Actions -> Azure with OpenID Connect. No client secret or certificate is ever created.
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
  subject        = "repo:${var.github_repo}:environment:${each.key}"
}
