# Tasks: Bootstrap (state backend + GitHub OIDC)

**Input**: [spec.md](spec.md), [plan.md](plan.md)
Format: `[ID] [P?] [Story] Description`. `[P]` = can run in parallel.

## Phase 1: Setup
- [x] T001 Repo skeleton, README, .gitignore
- [x] T002 [P] Quality gates: `.tflint.hcl`, `trivy.yaml`, `.trivyignore`, `scripts/check.sh`
- [x] T003 [P] CI `.github/workflows/ci.yml` (SHA-pinned), CODEOWNERS, Dependabot, pre-commit
- [x] T004 [P] Constitution, engineering standards, CLAUDE.md / AGENTS.md

## Phase 2: User Story 1 - State backend (P1) 🎯 MVP
- [x] T005 [P] [US1] Tests `modules/state-storage/tests/state_storage.tftest.hcl` (security baseline, validation)
- [x] T006 [US1] Module `modules/state-storage`
- [x] T007 [US1] Root `platform/bootstrap` (RG, suffix, module call, tags)
- [x] T008 [US1] Owner: `terraform plan` on Mac, review (11 to add, 2026-12-23)
- [x] T009 [US1] Owner: `terraform apply` (done 2026-12-23); verify shared-key access is refused

## Phase 3: User Story 2 - GitHub OIDC (P2)
- [x] T010 [P] [US2] Tests `modules/github-oidc/tests/github_oidc.tftest.hcl`
- [x] T011 [US2] Module `modules/github-oidc`
- [ ] T012 [US2] Owner: set repo variables from `terraform output github_variables`; create environments `platform` (required reviewer) and `domain`
- [ ] T013 [US2] Verify login from a workflow in `platform` (done in feature 005)

## Phase 4: User Story 3 - Owner grant flag (P3)
- [x] T014 [US3] `grant_github_owner` variable + test `owner_grant_can_be_disabled`

## Phase 5: Polish
- [x] T015 `scripts/check.sh` green in container (2026-12-23)
- [ ] T016 Owner runs `scripts/check.sh` on Mac
- [ ] T017 Generate lock file for Mac + CI: `terraform providers lock -platform=darwin_amd64 -platform=darwin_arm64 -platform=linux_amd64`, commit `platform/bootstrap/.terraform.lock.hcl`

## Later (not this feature)
- Revisit with the owner how repo skills work when the first one is written (new-terraform-module, after features 002-003).
