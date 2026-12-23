# Implementation Plan: Bootstrap (state backend + GitHub OIDC)

**Branch**: `001-bootstrap` | **Date**: 2026-12-23 | **Spec**: [spec.md](spec.md)

## Summary
Two reusable modules (`state-storage`, `github-oidc`) composed by a thin root stack `platform/bootstrap`
with local state. Quality gates and CI land in the same PR because every later feature depends on them.

## Technical Context
- **Language/Version**: Terraform >= 1.9 (CI pins 1.17.3)
- **Primary Dependencies**: hashicorp/azurerm ~> 5.16, hashicorp/azuread ~> 3.10, hashicorp/random ~> 3.6
- **Testing**: `terraform test` with mock providers; tflint 0.66 (+ azurerm ruleset 0.33.0); Trivy 0.77
- **Target Platform**: Azure (canadaeast), Entra ID Free tenant, GitHub Actions
- **Constraints**: no secrets anywhere; Entra-only data planes; cost < $2/month
- **Scale/Scope**: one subscription, ~10 stacks writing state

## Constitution Check
| Principle | Status |
|---|---|
| I. Platform/domain separation | Pass: bootstrap is platform; no domain code |
| II. Identity first, secrets never | Pass: OIDC only, shared keys off, no outputs are secrets |
| III. Everything as code, tested | Pass: 9 tests; check.sh green; 3 Trivy exceptions documented |
| IV. Small, reviewed, reversible | Pass: one PR; `prevent_destroy` on state; owner applies |
| V. Cost-aware | Pass: LRS, no CMK/Key Vault (documented trade-off) |
| VI. Fictional/synthetic | Pass: no data |

## Project Structure
```
modules/state-storage/      versions.tf variables.tf main.tf outputs.tf README.md tests/
modules/github-oidc/        versions.tf variables.tf main.tf outputs.tf README.md tests/
platform/bootstrap/         versions.tf variables.tf main.tf outputs.tf terraform.tfvars.example tests/
scripts/check.sh            .tflint.hcl  trivy.yaml  .trivyignore
.github/workflows/ci.yml    .github/CODEOWNERS  .github/dependabot.yml  .pre-commit-config.yaml
```

## Complexity Tracking
| Choice | Why | Simpler option rejected because |
|---|---|---|
| Owner role for GitHub identity | later stacks create role assignments | RBAC Admin + Contributor needs two grants and conditions; revisit in an "enterprise upgrade" item |
| Public network on state account | GitHub-hosted runners have no stable IPs | private endpoint needs self-hosted runner + VNet cost |
| Local state for bootstrap | it creates the backend | chicken-and-egg |
| Local apply, not GitHub Actions (one time) | Actions signs in with the OIDC identity bootstrap creates | a bootstrap secret would break principle II |
