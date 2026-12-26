# ai-gateway
The platform's AI Gateway: Entra only (no keys), the 3 Foundry models through the gateway's own identity, the 5 Lab 1a
aliases (`fast`, `careful`, `summarize`, `llm-router`, `auto`), 100 requests per 120 s per caller, and telemetry to the
platform App Insights without payloads. The owner gets **AI Gateway Models User** on each alias.

Reads the foundation state (resource group, App Insights) and the foundry state (account, endpoint, deployments).
Its own state, so it can be destroyed and rebuilt alone: the gateway is billed per hour from 2027-01-01 (unverified,
see spec 004 SC-004).

Optional `DEPLOY_PRINCIPAL_ID` grants the deploy identity Models User on each alias so the post-apply smoke test can
call them. Applied by GitHub Actions (`platform` workflow, stack `ai-gateway`, approval required).
