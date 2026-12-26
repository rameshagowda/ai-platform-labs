# Engineering standards (enterprise grade, lab-sized)

| Area | Standard | Where |
|---|---|---|
| Structure | Reusable `modules/` (no provider blocks, typed + validated variables, documented outputs); thin root stacks in `platform/*` and `domain/*`; one state file per stack | repo layout |
| Versions | Terraform >= 1.9 (CI 1.17.3); providers pinned `~>` in roots, ranges in modules; actions pinned by commit SHA; Dependabot weekly | `versions.tf`, `.github/dependabot.yml` |
| Identity | GitHub → Azure via OIDC federated credentials, environment-scoped subjects; no secrets in repo, tfvars or workflows | `modules/github-oidc` |
| Security baseline | Entra-only data planes (local auth / shared keys off), TLS 1.2, private by default, least-privilege roles at the narrowest scope (alias, tool server, agent) | each module |
| Static checks | `terraform fmt`, `validate`, tflint (terraform recommended + azurerm ruleset), Trivy IaC scan, gitleaks | `scripts/check.sh`, `.pre-commit-config.yaml` |
| Tests | `terraform test` unit tests with mocked providers per module and stack (security assertions, validation failures); integration tests after apply (smoke calls through the gateway) | `tests/*.tftest.hcl` |
| Accepted risk | Every scanner exception in `.trivyignore` with reason + date | `.trivyignore` |
| Policy | Azure Policy as code from the foundation layer: allowed locations, required `project` tag, deny local auth on Cognitive Services, deny shared-key storage | `platform/foundation` (PR 2) |
| Change flow | PR → CI gates → review (CODEOWNERS) → plan artifact → manual apply with environment approval; never apply on `pull_request` | `.github/workflows` |
| Drift | Scheduled `terraform plan -detailed-exitcode` per stack, alert on drift | PR 9 |
| Cost | Tags `project`, `layer`, `managed_by`; budget alert; teardown workflow; paid features behind flags | foundation + workflows |
| Docs | Module README, decisions in `docs/`, rebuild plan updated each PR | `docs/` |
