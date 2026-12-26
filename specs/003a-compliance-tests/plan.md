# Implementation Plan: Compliance checks on every plan + smoke tests after every apply

**Branch**: `003a-compliance-tests` | **Date**: 2026-12-26 | **Spec**: [spec.md](spec.md)

## Summary
Add `policy/` with Rego rules over Terraform plan JSON and their tests, run them in the platform workflow's plan
step and in `scripts/check.sh`; add `tests/smoke/<stack>.sh` run at the end of each apply.

## Technical Context
- **Decided 2026-12-26: Conftest 0.71.1** (OPA 1.21, Rego v1), pinned + sha256-verified download; `conftest verify` runs the rule tests. Spike notes:
  - **Conftest** (OPA): built for plan JSON (`input.resource_changes`), `opa test` for rule tests; one more pinned binary.
  - **Trivy custom checks**: no new tool, but documented inputs are Trivy's `cloud` schema / `terraform-raw`; plan-JSON support for azapi resources unverified.
  - Preference: Conftest unless the spike shows Trivy handles plan JSON generically.
- Plan JSON produced with `terraform show -json tfplan` inside the job; never written to the summary or artifacts.
- Smoke tests: `az` CLI with the job's OIDC login (`azure/login`, SHA-pinned) or REST with the Terraform OIDC token; Entra data-plane token for model calls (deploy identity needs a data-plane role on the project → grant in 003 stack, least privilege, or run smoke tests with the plan identity plus Foundry User; decide in tasks).

## Constitution Check
| Principle | Status |
|---|---|
| I. Platform/domain separation | Pass: rules apply to both; domain stacks reuse them |
| II. Identity first, secrets never | Pass: plan JSON stays in the job; smoke tests use OIDC identities |
| III. Everything as code, tested | Pass: this feature *is* tests; rules have their own tests |
| IV. Small, reviewed, reversible | Pass: CI-only change; no Azure resources (except possibly one role for smoke tests) |
| V. Cost-aware | Pass: a few model calls per apply |
| VI. Fictional/synthetic | Pass |

## Project Structure
```
policy/terraform/*.rego            rules (package per rule)
policy/terraform/*_test.rego       allowed + denied example inputs
policy/exceptions.yaml             reason + date per entry (empty)
tests/smoke/foundation.sh          RG tags, App Insights workspace-based, 4 policy assignments present
tests/smoke/foundry.sh             disableLocalAuth, each deployment answers via Entra, role scope
.github/workflows/platform.yml     plan step: show -json | rules; apply job: smoke test
scripts/check.sh                   + rule tests
```

## Complexity Tracking
| Choice | Why | Simpler option rejected because |
|---|---|---|
| Rules on the plan, not only HCL scanning | sees computed values and the real stack composition | Trivy/tflint see source, not what will change |
| Smoke tests in the apply job | the deploy run itself proves the result | manual checks don't repeat and aren't recorded |
| Skip apply-based `terraform test` | slow, costs money, duplicates smoke tests | — |
