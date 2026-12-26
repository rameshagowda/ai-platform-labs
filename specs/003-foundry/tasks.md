# Tasks: Foundry account, project and model deployments

**Input**: [spec.md](spec.md), [plan.md](plan.md)

## Code (this PR)
- [x] T001 `modules/foundry`: Entra-only AI Services account, project, pinned deployments, App Insights connection (azapi), project roles; README; 7 tests
- [x] T002 `platform/foundry`: reads foundation state, module call, owner gets Foundry User, purge on destroy; 2 tests
- [x] T003 `platform.yml`: stack `foundry` (PR plan + manual apply); PR/plan job plans a never-applied stack against empty state (Reader can't create state)
- [x] T004 `scripts/check.sh` green

## Owner
- [x] T005 Set GitHub variable `OWNER_PRINCIPAL_ID` (`az ad signed-in-user show --query id -o tsv`) before the PR plan
- [x] T006 Review the PR plan (`plan (foundry)`): ~8 to add, all in `rg-ailab-platform`
- [x] T007 Merge; run `platform` workflow, stack `foundry`; read the plan job summary; approve
- [x] T008 Verify: Entra call to `gpt-5-nano` works; key auth refused; project visible in the Foundry portal; Policy "AI Services key access" lists the new account as compliant
