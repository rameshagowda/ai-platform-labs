# Feature Specification: AI Gateway, models, aliases, telemetry and baseline policy

**Feature Branch**: `004-ai-gateway`
**Created**: 2026-12-26
**Status**: Draft (spec + plan for owner review; no code yet)
**Input**: rebuild the portal-built gateway (`ai-platform-gateway`, see [current-state](../../docs/current-state.md))
as code, on the new Foundry account from 003, Entra-only. Tool servers are not in this step: they need the domain
Function App and move to 006.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - One governed endpoint for the 3 models (Priority: P1)
As the platform owner, I get an Azure AI Gateway whose managed identity calls the new Foundry account, with the same
3 models as today, so apps and agents call one endpoint with an Entra token and never see a Foundry endpoint or key.

**Why this priority**: agents (007) and the chat app (008) call models only through the gateway.
**Independent Test**: with an Entra token for `https://ai.gateway.azure.com/.default`, a Responses API call to alias
`fast` on the new gateway returns text; the same call with any key is refused (local auth disabled).

**Acceptance Scenarios**:
1. **Given** the stack is applied, **When** I list the gateway's models, **Then** I see `gpt-5-nano`, `gpt-5-mini`,
   `gpt-5-4-nano`, each pointing at the matching 003 deployment, each serving `/openai/v1/responses` and
   `/openai/v1/chat/completions`.
2. **Given** local auth is disabled, **When** I look for API keys, **Then** there are none (no `apiKeys` resources).

### User Story 2 - The same 5 aliases, with the same routing (Priority: P1)
As the platform owner, I get the 5 aliases I tested in Lab 1a, so callers keep sending the same `model` names.

| Alias | Routing (as built 2026-12-23) |
|---|---|
| `fast` | gpt-5-nano |
| `careful` | gpt-5-mini |
| `summarize` | gpt-5-4-nano |
| `llm-router` | all 3, weight 1 each, session affinity on the `session-id` header |
| `auto` | auto model selection, objective Quality, over gpt-5-mini + gpt-5-nano |

**Independent Test**: one call per alias through the gateway succeeds (smoke test after apply).

### User Story 3 - Telemetry and a rate limit from day one (Priority: P1)
As the platform owner, every gateway call lands in the platform App Insights (002) with the caller's tenant, object
and app ids, but no prompt or response bodies, and each caller is limited to 100 requests per 120 seconds.

**Independent Test**: after one smoke call, App Insights shows a gateway trace with `oid`; a burst over the limit gets 429.

### User Story 4 - Only the identities I name can call an alias (Priority: P2)
As the platform owner, I list who gets "AI Gateway Models User" on which alias (me on all 5 now; agents and the app
in 007/008). Access is code-reviewed and scoped to the alias, never the gateway.

### User Story 5 - Tear down and rebuild on demand (Priority: P2)
As the platform owner, I can destroy only this stack (the one with a fixed price from 2027-01-01) and rebuild it the
same day, while Foundry, monitoring and policy stay.

**Independent Test**: `terraform destroy` then `apply` of the stack succeeds without manual steps.

### Edge Cases
- Gateway activation can take more than 30 minutes; the create timeout is 60 minutes (as Microsoft's reference does).
- The App Insights OTLP endpoints and Data Collection Rule appear a few minutes after the component is created. 002 was
  applied hours ago, so they exist; if they are missing, the plan fails with a clear message instead of a half apply.
- A new gateway gets a new hostname. Nothing that calls the old gateway changes in this step; callers move in 007/008.
- Gateway-scope policies live in the `default` workspace, which the service creates. Declaring the workspace as a new
  resource would replace it, so this step only updates its `policies` property.
- Old and new gateways run side by side until cut-over (010). See cost under Success Criteria.

## Requirements *(mandatory)*

### Functional Requirements
- **FR-001**: Stack `platform/ai-gateway` in RG `rg-ailab-platform`, region `canadaeast`, own state key
  `platform-ai-gateway.tfstate`, so it can be destroyed alone.
- **FR-002**: Gateway (`Microsoft.ApiManagement/aigateways`) with system-assigned identity, **local auth disabled**,
  public network access on (no private networking in this lab), tags `project`, `layer=platform`, `managed_by`.
- **FR-003**: Gateway identity gets **Foundry User** on the 003 Foundry account only.
- **FR-004**: One Foundry model provider using the gateway's managed identity (no key), and one gateway model per 003
  deployment, from a map (name, deployment, version, endpoints).
- **FR-005**: Aliases from a map: name, backend models with optional weight and priority, optional session affinity
  key, optional auto selection objective. The 5 aliases above are the default value.
- **FR-006**: OpenTelemetry exporter to the platform App Insights with managed identity, `payloadCapture = false`,
  claim attributes `tid`, `oid` (all signals), `appid`, `azp` (logs, traces). Gateway identity gets **Monitoring
  Metrics Publisher** on the component's Data Collection Rule only.
- **FR-007**: Workspace baseline: `requestRateLimit` 100 per `PT120S` per identity, as today, set from Terraform.
- **FR-008**: Alias role grants from a map (label → principal id, aliases); role **AI Gateway Models User** at alias
  scope. Default: the owner on all 5. The deploy identity gets it too when `smoke_principal_id` is set (as in 003).
- **FR-009**: Reads 002 (RG, App Insights id) and 003 (account id, endpoint, deployment names) through
  `terraform_remote_state` with Entra auth.
- **FR-010**: Outputs for later stacks: gateway id, hostname, models base URL, alias ids by name, identity principal id.
- **FR-011**: Compliance rules (003a) cover the new resource types: the tag rule knows which gateway child types
  cannot hold tags, and a new rule refuses a gateway with local auth on.
- **FR-012**: Smoke test after apply: gateway local auth off, telemetry exporter and workspace policy present, the
  owner's alias grants exist, and one Responses call per alias through the gateway (when the deploy identity has access).

### Key Entities
- **Gateway**: the single endpoint for models (and tools from 006). Fixed price from 2027-01-01.
- **Model provider / model**: how the gateway reaches each Foundry deployment, with the gateway's own identity.
- **Alias**: the `model` name callers send; the RBAC scope for callers.
- **Telemetry exporter**: OTLP to App Insights; who called what, never the content.

## Success Criteria *(mandatory)*
- **SC-001**: `scripts/check.sh` green with new module tests (local auth off, Foundry-only role scope, payload capture
  off, alias validation, role scope) and new rule tests.
- **SC-002**: PR plan shows only new resources in `rg-ailab-platform`; apply runs from GitHub with owner approval.
- **SC-003**: Smoke test passes: one successful call per alias with an Entra token; no keys exist.
- **SC-004**: Cost is stated, not assumed. **Unverified (2026-12-26, news articles, not the Azure pricing page):**
  from 2027-01-01, $500 per gateway per month billed hourly (about $0.68 an hour) including 10M requests, then $20
  per million. Sources disagree on whether the 10,000 free requests a month are per gateway or per subscription, and
  whether a gateway under that count pays the base fee. Until the pricing page says, assume each running gateway
  costs about $16 a day from Jan 1. This is why FR-001 keeps the gateway in its own stack.

## Assumptions
- API version `2026-11-01` for all gateway types (Microsoft's Terraform reference, lab 21, MIT licence, checked
  2026-12-26). The resource has no azurerm schema; azapi is used with schema validation off.
- The new gateway resource needs no `sku` in its body (the reference sends none; the old one reports `Standard`).
  Checked at implementation.
- `disableLocalAuth` is accepted in the body on create. Today's gateway shows `false`; earlier docs said only the
  portal could turn local auth on, and it is off by default. Checked at implementation.
- The gateway is supported in `canadaeast` (today's gateway runs there).
