# AI Labs rebuild plan: portal build → Terraform (draft for Ramesha's review, 2026-12-23)

Method: GitHub Spec Kit. Step N = feature `specs/00N-<name>/` (spec → plan → tasks → code), one PR each.
Rule: every step is a small PR you review. Nothing touches Azure until you run it (or approve the workflow).
Old `rg-ai-labs` stays untouched until the new stack passes the same tests; then you delete it.

## What exists today (from inventory 2026-12-23, the spec)

| Area | Today (portal) | In code |
|---|---|---|
| Gateway | `ai-platform-gateway`, SKU **Standard** (not legacy), public, system MI, `disableLocalAuth: false` + built-in `master` key | same SKU; **local auth off, no master key use** |
| Workspace policy | rate limit 100 / 120 s per identity | script (`az rest` PATCH), as Microsoft does |
| Models (gateway) | gpt-5-nano, gpt-5-mini, gpt-5-4-nano (+ stale `deepseek-v41-flash`) | 3 models, DeepSeek dropped |
| Aliases | fast, careful, summarize, llm-router (weights + session-id affinity), auto (Quality, mini+nano) | all 5 |
| Tool servers | learn (allow `*_search`, block `*code_sample*`, 5/30 s), wm-admin (OpenAPI wmapi + MCP wm, failOpen on OpenAPI), wm-policy (OpenAPI, ns policy), wm-claims (OpenAPI, ns wmc), wm-service (MCP, ns wms); backend auth = `x-functions-key` header | all 5; wm-admin set failClosed |
| Telemetry | OTLP exporter → App Insights DCR, claims tid/oid/appid/azp, no payload capture | same |
| Foundry | `foundry-ai-platform-labs` S0, custom domain, local auth ON, public; project `ai-labs-project`; 3 deployments GlobalStandard cap 10, DefaultV2 RAI | local auth **off** |
| Agents | supervisor v3, claims v1, policy v1, service v2 (hosted, 0.25 CPU / 0.5 Gi, responses 2.0.0) | azd, same code |
| Tools backend | Flex Function `func-waterdown-mcp-11740` (Python 3.13, 2 GB), `stwaterdown11740` tables, deployment storage via **connection string** | deployment storage via **managed identity** |
| Chat app | `app-ask-watmu` on B1 `asp-ailab-chat`, Python 3.13, gunicorn 1 worker, Easy Auth with **client secret** | same; secret question below |
| Monitoring | Log Analytics + App Insights (Foundry wizard) | same, tagged |
| Roles | 30 assignments (gateway MI → Foundry User; agents → own alias + tool server + Metrics Publisher; app MI → supervisor only; you) | all in code |

## Steps (one PR each)

| # | PR | You do | Check |
|---|---|---|---|
| 0 | — | Tools: `brew install hashicorp/tap/terraform tflint trivy pre-commit`. Repo created (public). Install Claude GitHub App on it. | `terraform version` ≥ 1.9 |
| 1 | Repo skeleton, standards, CI gates, modules `state-storage` + `github-oidc`, `platform/bootstrap` | `terraform apply` locally once; copy outputs to GitHub repo **variables** | state container exists; OIDC app in Entra |
| 2 | `platform/foundation`: new RG `rg-ailab-platform`, Log Analytics, App Insights (OTLP on) | `plan`, read it, `apply` | resources tagged project=ailab1 |
| 3 | `platform/foundry`: account (new name), project, 3 model deployments | `plan`/`apply`; quota check first (same models in 2 accounts) | portal shows deployments |
| 4 | `platform/ai-gateway`: gateway, provider, models, 5 aliases, telemetry + roles, policy script | `plan`/`apply`, run curl test vs alias `fast` | 200 via Entra token, 403 without role |
| 5 | Workflows `platform-up` / `platform-down` (plan on PR, apply on manual run with approval) | approve first run | same result from GitHub |
| 6 | `domain/waterdown/tools`: RG `rg-ailab-waterdown`, storage + seed data, Flex app + code, 5 tool servers | `plan`/`apply`, run mcp tests | 9 tools via wm-admin, allow-lists hold |
| 7 | `domain/waterdown/agents`: azd deploy 4 agents, A2A cards, role grants (2nd apply, after identities exist) | `azd deploy`, then `apply` | supervisor answers end to end |
| 8 | `domain/waterdown/apps/ask-watmu`: plan, app, app reg, Easy Auth, assignment, deploy | `plan`/`apply`, sign in | chat works |
| 9 | `domain-deploy` workflow; full down/up rehearsal | run down, then up | rebuild time + cost noted |
| 10 | — | **Your go**: delete `rg-ai-labs`, purge old Foundry | nothing left billing |

## Decisions I made (say if you disagree)
- Two RGs: `rg-ailab-platform` (gateway, Foundry, monitoring) and `rg-ailab-waterdown` (functions, storage, app). Same split as platform/ vs domain/.
- Hosted agents deployed by azd (not Terraform data-plane resource): what you know, and source-based (no container registry).
- New names get a short random suffix (globally unique names cannot clash with the old stack).
- Function key for tool-server auth will sit in Terraform state (state is Entra-only, private). Better option (gateway MI → Function auth) is a later item, unverified.

## Open questions
1. Easy Auth secret: keep a client secret (in state, rotate) or try federated managed identity credential (no secret; unverified for Easy Auth here).
2. Unknown service principals hold subscription **Owner** (8557104b…) and Contributor/AcrPush/AKS roles (from older experiments?). Review and remove if not yours. I won't touch them.
3. Gateway billing starts 2027-01-01 (~$500 / gateway / month, unverified). Two gateways after Jan 1 = double. Recommend: delete the old gateway by Dec 31 even if the rest of the old stack stays a bit longer.
