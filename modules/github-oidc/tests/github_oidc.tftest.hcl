mock_provider "azuread" {}

variables {
  display_name        = "test-oidc"
  github_repo         = "rameshagowda/ai-platform-labs"
  github_environments = ["platform", "domain"]
  owner_object_ids    = ["11111111-1111-1111-1111-111111111111"]
}

run "environment_scoped_subjects" {
  command = plan
  assert {
    condition     = azuread_application_federated_identity_credential.environment["platform"].subject == "repo:rameshagowda/ai-platform-labs:environment:platform"
    error_message = "subject must be environment-scoped"
  }
  assert {
    condition     = azuread_application_federated_identity_credential.environment["domain"].issuer == "https://token.actions.githubusercontent.com"
    error_message = "issuer must be GitHub Actions"
  }
}

run "rejects_empty_environments" {
  command = plan
  variables {
    github_environments = []
  }
  expect_failures = [var.github_environments]
}
