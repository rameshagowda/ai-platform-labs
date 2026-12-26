# Tasks: Compliance checks on every plan + smoke tests after every apply

**Input**: [spec.md](spec.md), [plan.md](plan.md)

## Code (this PR)
- [x] T001 `policy/terraform`: 6 rules (AIL-001 tags, -002 Entra-only data planes, -003 regions, -004 no privileged roles, -005 pinned models, -006 workspace-based App Insights) + `lib.rego`
- [x] T002 `policy/terraform/rules_test.rego`: 21 tests (deny + allow per rule, exceptions, expiry); in `scripts/check.sh` and CI
- [x] T003 `policy/exceptions.yaml`: rule + address + reason + expiry; empty
- [x] T004 `platform.yml`: plan → `terraform show -json` → conftest (plan JSON never leaves the runner); `changes` + `platform-ok` gate on every PR
- [x] T005 `tests/smoke/{foundation,foundry}.sh` after apply (azure/login OIDC, SHA-pinned); results in the run summary
- [x] T006 `platform/foundry`: optional `smoke_principal_id` → Foundry User on the project for the deploy identity (model smoke calls)
- [x] T007 `.github/rulesets/main.json` (PR + required checks `terraform`, `platform-ok`)

## Owner
- [ ] T008 Set variable `DEPLOY_PRINCIPAL_ID` = `az ad sp show --id <AZURE_CLIENT_ID> --query id -o tsv` (deploy identity's object id)
- [ ] T009 Review PR checks: `plan (foundation)` No changes + rules pass; `plan (foundry)` 1 to add (smoke role) + rules pass; `platform-ok` green
- [ ] T010 Merge; then create the ruleset: `gh api -X POST repos/rameshagowda/ai-platform-labs/rulesets --input .github/rulesets/main.json`
- [ ] T011 Run `platform` (stack foundry), approve; smoke summary shows local auth off, role, 3 models answering
- [ ] T012 Run `platform` (stack foundation), approve (No changes); smoke summary shows tags, workspace-based App Insights, 4 policies
