# github-oidc
Entra app + service principal for GitHub Actions with federated credentials only (no secret, no certificate).
Trusts `repo:<owner>/<repo>:environment:<env>` subjects only, so branches, PRs and forks cannot get a token.
Tests: `terraform test` (mocked provider).
