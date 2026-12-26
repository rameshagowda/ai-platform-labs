# Feature Specification: Foundry account, project and model deployments

**Feature Branch**: `003-foundry`
**Created**: 2026-12-26
**Status**: Draft (spec + plan for owner review; no code yet)
**Input**: rebuild the portal-built Foundry (`foundry-ai-platform-labs`, see [current-state](../../docs/current-state.md)) as code, Entra-only.

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Models available through Entra only (Priority: P1)
As the platform owner, I get a Foundry account (AI Services) with the same 3 model deployments as today, reachable only
with Entra tokens, so the gateway (004) and hosted agents (007) have models without any API key existing.

**Why this priority**: the gateway imports these deployments in 004; nothing else in the platform works without them.
**Independent Test**: with my own `az login` token, a Responses API call to `gpt-5-nano` on the new account succeeds;
the same call with an API key is refused (local auth disabled).

**Acceptance Scenarios**:
1. **Given** the stack is applied, **When** I list deployments, **Then** I see `gpt-5-nano`, `gpt-5-mini`, `gpt-5.4-nano` (GlobalStandard, capacity 10, `Microsoft.DefaultV2` content filter).
2. **Given** local auth is disabled, **When** anyone asks for account keys, **Then** there are none to use, and policy "AI Services key access disabled" (002) reports the account as compliant.

### User Story 2 - A project for agents (Priority: P1)
As the platform owner, I get a Foundry project with its own managed identity, connected to the platform App Insights,
so hosted agents (007) deploy into it and their traces land in the same place as gateway telemetry.

**Independent Test**: the project shows in the Foundry portal; its App Insights connection points at `appi-ailab-platform-*`.

### User Story 3 - Tear down and rebuild without quota traps (Priority: P2)
As the platform owner, I can destroy and re-create the stack the same day: the destroyed account is purged, not left in
48-hour soft delete holding its name and model quota.

**Independent Test**: `terraform destroy` then `apply` of the stack succeeds without a manual purge.

### User Story 4 - Only the people and services I name can use it (Priority: P2)
As the platform owner, I can list the principals that get data-plane roles on the project (me now; agents and the
gateway in later features), so access is code-reviewed, least-privilege, at the narrowest scope.

### Edge Cases
- Model versions retire: deployments pin the version that works today and do not auto-upgrade; upgrades come via PR.
- GlobalStandard quota is per subscription, region and model: the old and new accounts both use 10K TPM per model until cut-over (010). Must fit within the subscription quota (not checked from here).
- `gpt-5.4-nano` is newer than the other two; if it is not offered in `canadaeast` at apply time, the apply fails loudly rather than silently skipping it.
- The old account stays untouched; new names carry the random suffix so they cannot clash.

## Requirements *(mandatory)*

### Functional Requirements
- **FR-001**: Stack `platform/foundry` in RG `rg-ailab-platform` (from 002), region `canadaeast`, own state key `platform-foundry.tfstate`.
- **FR-002**: AI Services account, SKU S0, custom subdomain, system-assigned identity, **local auth disabled**, project management enabled, public network access on (no private networking in this lab; flagged as a Trivy exception with reason and date if raised).
- **FR-003**: One project with system-assigned identity.
- **FR-004**: 3 deployments from a map variable (name, model, version, SKU, capacity); version pinned, no auto-upgrade; content filter `Microsoft.DefaultV2`.
- **FR-005**: Project connection to the platform App Insights using Entra (no instrumentation key copied into the connection).
- **FR-006**: Data-plane role grants from a map variable (label → principal id, role), scoped to the project; default: the owner gets "Azure AI User".
- **FR-007**: Provider configured to purge soft-deleted Cognitive Services accounts on destroy.
- **FR-008**: Outputs for later stacks: account id, endpoint, project id and endpoint, deployment names, account identity principal id.
- **FR-009**: Reads 002's outputs (RG, App Insights) through `terraform_remote_state` with Entra auth, not copied values.

### Key Entities
- **Foundry account**: the model host; the gateway (004) gets "Foundry User"-type access to it, defined there.
- **Project**: the agents' home (007); agent identities get roles at agent or project scope, defined there.
- **Deployment map**: single source of truth for model name, version, capacity.

## Success Criteria *(mandatory)*
- **SC-001**: `scripts/check.sh` green with new module tests (local auth off, version pinned, purge on destroy, role scope).
- **SC-002**: PR plan shows only new resources in `rg-ailab-platform`; apply runs from GitHub with owner approval.
- **SC-003**: Entra-token test call to each deployment returns a response; key call fails.
- **SC-004**: No added fixed cost: account and project are free, models are pay per token (unverified for project features).

## Assumptions
- The same models and versions are still offered in `canadaeast` GlobalStandard: `gpt-5-nano` 2025-08-07, `gpt-5-mini` 2025-08-07, `gpt-5.4-nano` 2026-03-17 (from the 2026-12-23 inventory; re-checked at implementation).
- Content filter `Microsoft.DefaultV2` is the built-in default (inventory shows it on all 3).
- The deploy identity (Owner) can create the role assignments; the plan identity (Reader) can plan them.
