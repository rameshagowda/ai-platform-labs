# Tasks: AI Gateway, models, aliases, telemetry and baseline policy

**Input**: [spec.md](spec.md), [plan.md](plan.md)

## Code (this PR)
- [x] T001 `modules/ai-gateway`: gateway (azapi, local auth off, MI, 60 min create), Foundry User on the given accounts; README; 6 tests
- [x] T002 `modules/ai-gateway-models`: Foundry provider (MI), models (map), aliases (fixed, weighted + session affinity, auto selection), workspace rate limit (PATCH), Models User per alias; README; 10 tests
- [x] T003 `modules/ai-gateway-telemetry`: OTLP endpoints read at plan time, Metrics Publisher on the DCR, exporter with payload capture off; README; 5 tests
- [x] T004 `platform/ai-gateway`: reads foundation + foundry state, the 3 models and 5 Lab 1a aliases, owner (and optional deploy identity) on every alias; 4 tests
- [x] T005 Rules: gateway child types untaggable (AIL-001); AIL-007 gateway local auth off; AIL-008 payload capture off; 6 rule tests
- [x] T006 `tests/smoke/ai-gateway.sh`: local auth, exporter, rate limit, owner grants, one call per alias (retries for role propagation)
- [x] T007 `platform.yml`: stack `ai-gateway` (choice + PR matrix)
- [x] T008 Docs: plan diagram, `docs/architecture.md`, rebuild plan; `scripts/check.sh` green

## Owner
- [ ] T009 Review the PR plan (`plan (ai-gateway)`): ~25 to add, all in `rg-ailab-platform`; compliance rules pass
- [ ] T010 Merge; run `platform`, stack `ai-gateway`; approve. Creation can take up to an hour
- [ ] T011 Read the smoke table: 8 checks + 5 alias calls
- [ ] T012 Decide when to delete the old `ai-platform-gateway` (recommended: by Dec 31)
