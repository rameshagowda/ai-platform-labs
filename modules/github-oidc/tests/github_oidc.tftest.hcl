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

run "immutable_subject_with_ids" {
  command = plan
  variables {
    github_ids = { owner_id = 28734007, repo_id = 1508635732 }
  }
  assert {
    condition     = azuread_application_federated_identity_credential.environment["platform"].subject == "repo:rameshagowda@28734007/ai-platform-labs@1508635732:environment:platform"
    error_message = "with ids, subject must use GitHub's immutable owner@id/repo@id format"
  }
}

run "rejects_zero_ids" {
  command = plan
  variables {
    github_ids = { owner_id = 0, repo_id = 1 }
  }
  expect_failures = [var.github_ids]
}
