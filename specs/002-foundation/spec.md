# Feature Specification: Platform foundation + platform pipeline

**Feature Branch**: `002-foundation`
**Created**: 2026-12-26
**Status**: Draft (spec + plan for owner review; no code yet)
**Input**: "Infrastructure and security automation first"; "everything after bootstrap applied through GitHub Actions".

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Platform changes deploy from GitHub, with my approval (Priority: P1)
As the platform owner, I want any platform stack to be planned on every PR and applied only when I start a run and
approve it, so nothing reaches Azure from a laptop or without review.

**Why this priority**: every later platform step (003-005) reuses this pipeline; doing it now keeps bootstrap the only local apply.
**Independent Test**: a PR that changes `platform/foundation` shows a plan in the PR checks; a manual run on `main`
waits for my approval in the `platform` environment, then applies exactly that plan.

**Acceptance Scenarios**:
1. **Given** a PR touching a platform stack, **When** CI runs, **Then** it posts `terraform plan` output (read-only identity use, no apply).
2. **Given** a manual "platform-apply" run for a stack, **When** I approve it, **Then** it applies the plan produced in the same run.
3. **Given** a run from a fork or a non-`main` branch, **When** it asks Azure for a token, **Then** it is refused.

### User Story 2 - A tagged, monitored home for the platform (Priority: P1)
As the platform owner, I get resource group `rg-ailab-platform` with Log Analytics and workspace-based Application
Insights, so Foundry, the gateway and agents (003-007) have one telemetry sink from day one.

**Independent Test**: after apply, App Insights shows a test trace sent with its connection string; resources carry `project`, `layer`, `managed_by`.

### User Story 3 - Guardrails as policy, not just habit (Priority: P2)
As the platform owner, I want Azure Policy to report anything that breaks the constitution: wrong region, missing
`project` tag, AI Services with key auth on, storage with shared keys on.

**Why this priority**: makes principle II/V checkable by Azure itself, including on the old portal-built stack.
**Independent Test**: Policy compliance view lists the old `foundry-ai-platform-labs` (key auth on) as non-compliant.

**Acceptance Scenarios**:
1. **Given** the assignments start in **Audit** mode, **When** evaluation completes, **Then** nothing existing breaks and non-compliance is visible.
2. **Given** a later decision to switch a rule to **Deny**, **When** changed via PR, **Then** only that rule's effect changes.

### User Story 4 - Cost alarm (Priority: P3)
As the platform owner, I get an email when monthly spend passes thresholds I set, so a forgotten resource is caught early.

### Edge Cases
- Platform-managed RGs Azure creates itself (e.g. App Insights managed RG, NetworkWatcherRG) have no tags: tag policy stays Audit, never Deny.
- Policy evaluation takes up to ~30 min after assignment; tests check assignments exist, not compliance results.
- Budget email address is personal data: a GitHub variable / tfvars value, never committed.

## Requirements *(mandatory)*

### Functional Requirements
- **FR-001**: Reusable GitHub workflow: `fmt` → `init` (remote state `platform-<stack>.tfstate`) → `validate` → `plan`; plan on PRs; apply only on `workflow_dispatch` from `main` in environment `platform`, using the saved plan.
- **FR-002**: Remote backend uses Entra auth (`use_azuread_auth`, OIDC), no storage keys.
- **FR-003**: Stack `platform/foundation` creates RG `rg-ailab-platform` (canadaeast), Log Analytics (30-day retention), workspace-based App Insights.
- **FR-004**: Diagnostic settings send the bootstrap state account's blob logs to Log Analytics (closes Trivy exception AZU-0057).
- **FR-005**: Subscription-scope policy assignments (built-in definitions, Audit): allowed locations, require `project` tag on resource groups, AI Services key access disabled, storage shared key access disabled.
- **FR-006**: Subscription budget with configurable amount and thresholds (default $100, 50/80/100 %) emailing a configured address.
- **FR-007**: Outputs for later stacks: RG name/id, Log Analytics id, App Insights id and connection string (marked sensitive).

### Key Entities
- **Platform pipeline**: one workflow file, stack chosen by input; state key per stack.
- **Foundation outputs**: consumed by 003 (Foundry connection), 004 (gateway telemetry), 006-008 (apps).

## Success Criteria *(mandatory)*
- **SC-001**: `scripts/check.sh` green with new module tests; CI shows a plan on the PR.
- **SC-002**: First apply of foundation happens from GitHub, approved by the owner; nothing applied locally.
- **SC-003**: Added monthly cost under $5 at lab volumes (Log Analytics ingestion is pay-per-GB; unverified estimate).
- **SC-004**: Policy compliance view shows the 4 assignments within an hour.

## Assumptions
- GitHub environments `platform` and `domain` exist with the owner as required reviewer (step B, 2026-12-23; not verified from here).
- Built-in policy definitions exist for all four rules; exact ids are pinned in plan.md after checking.
- App Insights OTLP ingestion (needed by the gateway exporter in 004) may need a separate setting; to be verified in plan.md.
