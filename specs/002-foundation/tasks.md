# Tasks: Platform foundation + platform pipeline

**Input**: [spec.md](spec.md), [plan.md](plan.md)
Format: `[ID] [P?] [Story] Description`. `[P]` = can run in parallel.

## Phase 1: Verify facts (before code)
- [x] T001 Policy definition ids checked against github.com/Azure/azure-policy (2026-12-26): e56962a6 allowed locations (Audit/Deny), 96670d01 RG tag (deny-only, so DoNotEnforce in Audit mode), 71ef260a AI Services key access (Audit/Deny), 8c6a50c6 storage shared key (Audit/Deny)
- [x] T002 App Insights OTLP: no azurerm argument; azapi `AzureMonitorWorkspaceIngestionMode = "Enabled"` (Microsoft AI Gateway lab 21 pattern, MIT)
- [x] T003 azurerm 5.16 schema: Log Analytics uses `internet_*_access_type`; budget `notification` blocks

## Phase 2: Pipeline (US1)
- [x] T004 [US1] Bootstrap: read-only identity `ailabs-github-plan` (Reader + state Blob Data **Reader**; PR plans use `-lock=false`; fork PRs skipped), environment `plan`; test `plan_identity_is_read_only`
- [x] T005 [US1] `.github/workflows/platform.yml`: plan on PR with the plan identity; apply on manual run from main in `platform` (approval) with the deploy identity
- [ ] T006 [US1] Owner: re-apply bootstrap locally (expect **5 to add**), set variable `AZURE_PLAN_CLIENT_ID`
- [ ] T007 [US1] Owner: create GitHub environment `plan` (no rules); set **secret** `BUDGET_EMAIL` (public repo: variables print unmasked in logs)

## Phase 3: Foundation (US2-US4)
- [x] T008 [P] [US2] `modules/monitoring` + tests (OTLP on, workspace-based, retention/cap, Entra-only switch)
- [x] T009 [P] [US3] `modules/policy-baseline` + tests (Audit default, Deny switch, mode validation)
- [x] T010 [P] [US4] `modules/budget` + tests (3 actual-spend alerts, month-start validation, contact required)
- [x] T011 [US2] `platform/foundation` root: RG, modules, state-account blob diagnostics + tests
- [ ] T012 Owner: first foundation plan locally (creates the empty state blob the Reader identity needs); then run `platform` workflow (stack foundation), read the plan job summary, approve
- [ ] T013 Owner: verify App Insights, policy compliance view (within ~1 h), budget in Cost Management

## Phase 4: Polish
- [x] T014 `scripts/check.sh` green (7 roots, 21 tests, tflint, Trivy)
- [ ] T015 After apply: flip monitoring `disable_local_auth` to true once 006-008 senders use managed identities
