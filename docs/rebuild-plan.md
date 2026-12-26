# Rebuild roadmap

Method: GitHub Spec Kit. Each step is one feature `specs/NNN-name/` (spec, plan, tasks) and one PR.
Detail lives in the specs; this page is the index. As-built reference: [current-state.md](current-state.md). Overall picture: [architecture.md](architecture.md).

| # | Feature | Spec | Status |
|---|---|---|---|
| 1 | Bootstrap: state storage + GitHub OIDC (local, once) | [001-bootstrap](../specs/001-bootstrap/spec.md) | done (PR #1 merged 2026-12-26) |
| 2 | Foundation + platform pipeline: RG, Log Analytics, App Insights, Azure Policy, budget; plan/apply workflow | [002-foundation](../specs/002-foundation/spec.md) | merged; first Actions apply 2026-12-26 |
| 3 | Foundry: account, project, 3 model deployments | [003-foundry](../specs/003-foundry/spec.md) | done (applied from Actions 2026-12-26) |
| 3a | Compliance rules on every plan + smoke tests after every apply | [003a-compliance-tests](../specs/003a-compliance-tests/spec.md) | done (PRs 13-14, ruleset on main) |
| 4 | AI Gateway: gateway, models, 5 aliases, telemetry, baseline policy | [004-ai-gateway](../specs/004-ai-gateway/spec.md) | code in review |
| 5 | Workflows: platform-up / platform-down (all stacks in order) | 005-platform-workflows | planned |
| 6 | Domain tools: Function App, data, 5 tool servers | 006-waterdown-tools | planned |
| 7 | Domain agents: 4 hosted agents, A2A, role grants | 007-waterdown-agents | planned |
| 8 | Domain app: Ask WatMu + Easy Auth | 008-ask-watmu | planned |
| 9 | Workflow domain-deploy + full down/up rehearsal + drift check | 009-domain-workflow | planned |
| 10 | Cut-over: delete rg-ai-labs, purge old Foundry (owner's go) | 010-cutover | planned |

## Decisions (2026-12-23)
- Two RGs: `rg-ailab-platform` (gateway, Foundry, monitoring) and `rg-ailab-waterdown` (functions, storage, app). Same split as platform/ vs domain/.
- Hosted agents deployed by azd (not Terraform data-plane resource): what you know, and source-based (no container registry).
- New names get a short random suffix (globally unique names cannot clash with the old stack).
- Function key for tool-server auth will sit in Terraform state (state is Entra-only, private). Better option (gateway MI → Function auth) is a later item, unverified.

- Both GitHub environments share one OIDC identity with subscription Owner, so BOTH require owner approval. Before feature 006, split a narrower `domain` identity (domain RG only); then domain approval can be dropped.

## Open questions
1. Easy Auth secret: keep a client secret (in state, rotate) or try federated managed identity credential (no secret; unverified for Easy Auth here).
2. Unknown service principals hold subscription **Owner** (8557104b…) and Contributor/AcrPush/AKS roles (from older experiments?). Review and remove if not yours. I won't touch them.
3. Gateway billing starts 2027-01-01 (~$500 / gateway / month billed hourly, unverified; free-tier rule unclear, see 004 SC-004). Two gateways after Jan 1 = double. Recommend: delete the old gateway by Dec 31 even if the rest of the old stack stays a bit longer.
