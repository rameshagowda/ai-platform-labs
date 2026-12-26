# Implementation Plan: Foundry account, project and model deployments

**Branch**: `003-foundry` | **Date**: 2026-12-26 | **Spec**: [spec.md](spec.md)

## Summary
New stack `platform/foundry` composes one new module, `modules/foundry`, on top of 002's resource group and App
Insights. Native azurerm resources cover the account, project and deployments; only the project's App Insights
connection may need azapi (checked at implementation). The workflow gains `foundry` as a stack choice.

## Technical Context
- azurerm ~> 5.16 (schema checked 2026-12-26: `azurerm_cognitive_account` has `local_auth_enabled`, `project_management_enabled`, `custom_subdomain_name`; `azurerm_cognitive_account_project` and `azurerm_cognitive_deployment` exist)
- Provider feature `cognitive_account { purge_soft_delete_on_destroy = true }` (to verify the exact block name in 5.16)
- Role "Azure AI User" for the owner at project scope (to verify the role name/id is current)
- App Insights connection: `azurerm_cognitive_account_project_connection_*` vs azapi `projects/connections` with category `AppInsights` and `ProjectManagedIdentity` auth (today's portal setup) — choose at implementation, the one with no key
- Remote state of 002 read with `terraform_remote_state` (backend `azurerm`, `use_azuread_auth`); the plan identity has Blob Data Reader, so PR plans work

## Constitution Check
| Principle | Status |
|---|---|
| I. Platform/domain separation | Pass: platform stack; agents (domain) only consume its outputs |
| II. Identity first, secrets never | Pass: local auth off, Entra-only connection, no keys output |
| III. Everything as code, tested | Pass: module tests for local auth, pinned versions, purge, role scope, input validation |
| IV. Small, reviewed, reversible | Pass: new resources only, old account untouched; destroy purges cleanly |
| V. Cost-aware | Pass: no fixed-cost resources; models pay per token; capacity 10 |
| VI. Fictional/synthetic | Pass: no data |

## Project Structure
```
modules/foundry/                 account + project + deployments + project role grants (+ README, tests)
platform/foundry/                root: backend, providers, remote state of foundation, module call, outputs, tests
.github/workflows/platform.yml   stack choice: foundation, foundry
specs/003-foundry/tasks.md       written after this plan is approved
docs/rebuild-plan.md             step 3 status
```

## Complexity Tracking
| Choice | Why | Simpler option rejected because |
|---|---|---|
| Separate stack, not inside foundation | Foundry can be destroyed/rebuilt (cost, quota) without touching policy, budget or monitoring | one big stack couples unrelated lifecycles |
| `terraform_remote_state` for 002 outputs | values can't drift from what 002 created | copying ids into tfvars drifts silently |
| Deployments as a map | adding or retiring a model is a one-line PR | one resource block per model repeats code |
| Gateway's role on Foundry lives in 004, not here | the grant belongs with the thing that needs it; destroying the gateway removes it | granting here couples 003 to a gateway that may not exist |
