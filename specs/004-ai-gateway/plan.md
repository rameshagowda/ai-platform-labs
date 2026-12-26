# Implementation Plan: AI Gateway, models, aliases, telemetry and baseline policy

**Branch**: `004-ai-gateway` | **Date**: 2026-12-26 | **Spec**: [spec.md](spec.md)

## Summary
New stack `platform/ai-gateway` composes three new modules on top of 002 (RG, App Insights) and 003 (Foundry):
`ai-gateway` (gateway + its Foundry role), `ai-gateway-models` (provider, models, aliases, alias roles, workspace
baseline) and `ai-gateway-telemetry` (OTLP exporter + its role). All gateway types go through azapi, as in Microsoft's
Terraform reference (lab 21, MIT). The workflow gains `ai-gateway` as a stack; the smoke test calls every alias.

## Technical Context
- azapi ~> 2.14 (already pinned), types `Microsoft.ApiManagement/aigateways[/workspaces/{modelProviders[/models],aliases,telemetryExporters}]@2026-11-01`, `schema_validation_enabled = false`
- Role ids (from the reference; re-checked at implementation): Foundry User `53ca6127-db72-4b80-b1b0-d745d6d5456d`,
  AI Gateway Models User `a6b68e3d-a1f0-4c60-8678-237c050cf4ea`, Monitoring Metrics Publisher `3913510d-42f4-4e42-8a64-420c390055eb`
- Alias body fields from today's gateway (inventory 2026-12-23): `backendModels[].{resourceId,weight,priority,selectorModelName}`,
  `selectionOrder`, `sessionBackendPreference.key` (a CEL expression), `autoModelSelection.{objective,allowedRequestOverrides}`
- Workspace baseline: `azapi_update_resource` on `workspaces/default` with `properties.policies` only (PATCH). The
  reference uses a script because it merges into policies set by hand; a new gateway has none, so Terraform can own the
  array. If PATCH turns out to replace other properties, fall back to the reference script, with the reason in a comment.
- Telemetry: the reference waits for OTLP endpoints with a `local-exec` running `az`. Not needed here: 002's App
  Insights already has them, so a GET (`azapi_resource_action`) with a postcondition reads them; no shell, no `az` in apply.
- Remote state of 002 and 003 via `terraform_remote_state` (plan identity can read state blobs)

## Constitution Check
| Principle | Status |
|---|---|
| I. Platform/domain separation | Pass: platform stack; tool servers (domain backends) wait for 006 |
| II. Identity first, secrets never | Pass: local auth off, no API keys, MI to Foundry and to Monitor, alias-scoped roles |
| III. Everything as code, tested | Pass: module tests (local auth, role scopes, payload capture, alias validation), new Rego rule + tests, smoke test |
| IV. Small, reviewed, reversible | Pass: new resources only; old gateway untouched; own state, so destroy is one stack |
| V. Cost-aware | Flag: fixed price from 2027-01-01 (spec SC-004, unverified). Own stack so platform-down (005) can remove it alone |
| VI. Fictional/synthetic | Pass: no data |

## Project Structure
```
modules/ai-gateway/               gateway (MI, local auth off) + Foundry User on given accounts
modules/ai-gateway-models/        provider, models (map), aliases (map), Models User grants, workspace rate limit
modules/ai-gateway-telemetry/     OTLP endpoints read, Metrics Publisher on the DCR, exporter
platform/ai-gateway/              root: backend, providers, remote state of foundation + foundry, module calls, outputs, tests
policy/terraform/                 tags.rego: gateway child types untaggable; new gateway_auth.rego (AIL-007) + tests
tests/smoke/ai-gateway.sh         after apply: local auth off, exporter, policy, grants, one call per alias
.github/workflows/platform.yml    stack choice + PR matrix: foundation, foundry, ai-gateway
specs/004-ai-gateway/tasks.md     written after this plan is approved
docs/rebuild-plan.md, docs/current-state.md   step 4 status; new alias resource names
```

## Complexity Tracking
| Choice | Why | Simpler option rejected because |
|---|---|---|
| Separate stack from Foundry | the gateway is the one fixed-price item; destroy it alone | one stack would take the models down with it |
| Three modules, not one | each has its own lifecycle and roles (same split as Microsoft's reference) | one module mixes identity, routing and monitoring |
| Alias resources named by alias (`fast`, not `foundry-ai-platform-labs-gpt-5-nano`) | readable role scopes; agents re-granted in 007 anyway | keeping portal-generated names carries old account names into the new stack |
| Rate limit set by Terraform, not script | new gateway has no hand-set policies to merge | the script is only needed when people also edit in the portal |
| No local-exec wait for OTLP | 002 already exists; a postcondition fails clearly instead | `az` in apply needs CLI login in the job and hides a dependency |

## Open for the owner
1. **Old gateway and Jan 1**: recommendation stays as in the rebuild plan: delete `ai-platform-gateway` by Dec 31,
   once this one passes its smoke test. Lab 1 callers (agents, chat app) stop working until 007/008 point them here.
2. **Nightly teardown**: whether platform-down (005) should remove this stack when idle is decided in 005, after the
   pricing page confirms the free-tier rule.

## Design
```mermaid
flowchart LR
  caller["Caller<br/>(you, agents 007, app 008)<br/>Entra token"] -->|"model: fast / careful / summarize / llm-router / auto"| alias
  subgraph gw["platform/ai-gateway (own state)"]
    alias["Aliases<br/>Models User per alias"] --> model["Gateway models x3"]
    model --> prov["Foundry provider<br/>gateway MI, no key"]
    ws["default workspace<br/>100 req / 120 s per identity"]
    exp["Telemetry exporter<br/>no payloads"]
  end
  prov -->|"Foundry User"| foundry["platform/foundry<br/>3 deployments"]
  exp -->|"Metrics Publisher on DCR"| appi["platform/foundation<br/>App Insights (OTLP)"]
```
