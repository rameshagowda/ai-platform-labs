# Implementation Plan: Platform foundation + platform pipeline

**Branch**: `002-foundation` | **Date**: 2026-12-26 | **Spec**: [spec.md](spec.md)

## Summary
One reusable workflow runs any platform stack (plan on PR, approved apply on dispatch). First stack: foundation
(RG, Log Analytics, App Insights, state-account diagnostics, 4 Audit policies, budget). Three small modules.

## Technical Context
- Terraform 1.17.3 in CI; azurerm ~> 5.16 (verify latest at implementation); backend `azurerm` with OIDC + `use_azuread_auth = true`
- GitHub: `azure/login` not needed for Terraform (provider uses `ARM_USE_OIDC=true`, `ARM_CLIENT_ID`, `ARM_TENANT_ID`, `ARM_SUBSCRIPTION_ID`)
- Plan artifact: `tfplan` uploaded between plan and apply jobs of the same run (never applied across runs)
- To verify before code: built-in policy definition ids; App Insights OTLP setting in azurerm 5.16; budget resource arguments

## Constitution Check
| Principle | Status |
|---|---|
| I. Platform/domain separation | Pass: platform only; outputs are the contract for domain |
| II. Identity first, secrets never | Pass: OIDC, Entra state access; App Insights connection string output marked sensitive |
| III. Everything as code, tested | Pass: module tests for logs (retention, workspace mode), policy (effects = Audit), budget (thresholds) |
| IV. Small, reviewed, reversible | Pass: apply needs owner approval; policies Audit first |
| V. Cost-aware | Pass: budget alert; 30-day retention; no paid features |
| VI. Fictional/synthetic | Pass: no data |

## Project Structure
```
.github/workflows/platform.yml          plan on PR, apply on dispatch (input: stack)
modules/monitoring/                     Log Analytics + App Insights (+ tests)
modules/policy-baseline/                4 built-in assignments, effect variable (+ tests)
modules/budget/                         subscription budget (+ tests)
platform/foundation/                    root stack: RG + 3 modules + state-account diagnostic setting
specs/002-foundation/tasks.md           written after this plan is approved
```

## Complexity Tracking
| Choice | Why | Simpler option rejected because |
|---|---|---|
| Pipeline in this feature, not step 5 | owner wants no local applies after bootstrap | a local foundation apply would break that rule |
| Policies at subscription scope | they also report on the old portal stack | RG scope would miss it |
| Audit, not Deny | avoid breaking managed RGs and the old stack | Deny can come per rule via PR |
| Separate read-only plan identity (bootstrap change) | PR plans run without approval and without Owner rights | reusing the deploy identity would give every PR Owner, or need an approval per PR |
| Apply job re-plans, then applies that plan | plan artifacts on a public repo could expose sensitive values | artifact hand-off between jobs |
