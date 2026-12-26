# Feature Specification: Compliance checks on every plan + smoke tests after every apply

**Feature Branch**: `003a-compliance-tests`
**Created**: 2026-12-26
**Status**: Draft (spec + plan for owner review; no code yet)
**Input**: "introduce some unit testing for Infrastructure and compliance" (owner, 2026-12-26).

## User Scenarios & Testing *(mandatory)*

### User Story 1 - A PR that breaks a platform rule fails before apply (Priority: P1)
As the platform owner, I want every PR plan checked against our own rules, so a change that would, for example,
turn API keys back on or drop the `project` tag is red on the PR, not found later by Azure Policy.

**Why this priority**: Azure Policy (002) is Audit-only and acts after deployment; unit tests check modules in isolation
with mocks. Only a check on the real plan of the real stack sees what will actually change.
**Independent Test**: a test PR that sets `local_auth_enabled = true` on Foundry gets a red `plan (foundry)` naming the rule.

**Acceptance Scenarios**:
1. **Given** a plan that creates or updates a resource without tags `project`, `layer`, `managed_by`, **Then** the check fails naming the resource.
2. **Given** a plan with a Cognitive Services account with local auth on, or a storage account with shared keys on, **Then** it fails.
3. **Given** a plan with a resource outside `canadaeast`/`canadacentral`, **Then** it fails.
4. **Given** a plan granting Owner, Contributor or User Access Administrator, **Then** it fails (bootstrap, applied locally, is out of scope).
5. **Given** a model deployment without a pinned version or with auto-upgrade, **Then** it fails.
6. **Given** a compliant plan, **Then** the check passes and its summary lists the rules evaluated.

### User Story 2 - An apply that "succeeds" but isn't working or locked down turns red (Priority: P1)
As the platform owner, I want each stack's apply job to finish with automated smoke tests of the live resources, so
I don't repeat by hand what I checked for Foundry today.

**Independent Test**: after a `foundry` apply, the run summary shows: local auth disabled ✓, each deployment answers an
Entra-authenticated request ✓, project role is Foundry User at project scope ✓.

### User Story 3 - The rules themselves are tested (Priority: P2)
As the platform owner, I want each rule to have passing and failing example inputs run in `scripts/check.sh`, so a broken
rule can't silently pass everything.

### Edge Cases
- Plan JSON can contain sensitive values: it is checked inside the job and never uploaded or printed.
- Resources Azure tags itself or that have no `tags` argument (role assignments, deployments, policy assignments) are exempt from the tag rule by type, listed in one place.
- A justified exception needs a PR that adds it to an exceptions list with a reason and a date (same rule as `.trivyignore`).
- Smoke tests use the deploy identity: they may only read and call, never change.

## Requirements *(mandatory)*
- **FR-001**: Policy-as-code rules (Rego) evaluated against `terraform show -json` of each stack's plan, in PR plans and in the manual run's plan job.
- **FR-002**: Initial rules: required tags; no local auth / shared keys; allowed regions; no Owner/Contributor/UAA grants; pinned model versions with no auto-upgrade; App Insights workspace-based.
- **FR-003**: Each rule has unit tests (allowed and denied example plans) run by `scripts/check.sh` locally and in CI.
- **FR-004**: Per-stack smoke test script after apply (read-only calls + Entra data-plane calls), results in the run summary, non-zero exit on failure.
- **FR-005**: Exceptions file with reason and date per entry; empty today.
- **FR-006**: An always-running `platform-ok` job on every PR: green when all platform plans (incl. rules) pass or no platform path changed; red otherwise. Lets `main` require it without stalling docs-only PRs.
- **FR-007**: Owner-created ruleset on `main` (`.github/rulesets/main.json`): PR required, no force push or deletion, required checks `terraform` and `platform-ok`; no required approvals (sole maintainer). Before this, `main` had no protection, so red checks were advisory only (PR #3 merged red).

## Success Criteria *(mandatory)*
- **SC-001**: Current `foundation` and `foundry` plans pass all rules; a deliberately broken branch fails with a clear message.
- **SC-002**: Foundry smoke test reproduces today's manual checks in under 2 minutes.
- **SC-003**: No secrets or plan files appear in logs or artifacts.

## Assumptions
- Tool choice (Conftest/OPA vs Trivy custom checks) is settled in plan.md after a spike; Trivy's documented custom-check inputs centre on its own "cloud" schema, which may not cover azapi resources (unverified).
