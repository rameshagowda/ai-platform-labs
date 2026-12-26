# Current state: portal build in rg-ai-labs (inventory 2026-12-23)

The as-built reference every spec rebuilds from. Read-only snapshot; the old stack is deleted after cut-over.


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
