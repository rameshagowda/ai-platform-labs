# Architecture

The platform as code builds today. One state file per stack, so each can be destroyed and rebuilt alone. Every
caller uses an Entra identity; no API keys exist on any data plane. Per-feature designs are in each
`specs/NNN-*/plan.md`.

```mermaid
flowchart TB
  gh["GitHub Actions<br/>OIDC, no secrets"] -->|"plan: Reader<br/>apply: owner approval"| stacks
  subgraph boot["rg-ai-labs-bootstrap (local apply, once)"]
    state["State storage<br/>Entra only"]
    oidc["OIDC identities<br/>deploy + plan"]
  end
  subgraph stacks["rg-ailab-platform"]
    found["foundation<br/>Log Analytics, App Insights,<br/>policy, budget"]
    fdy["foundry<br/>account, project,<br/>3 model deployments"]
    gw["ai-gateway<br/>5 aliases, rate limit,<br/>telemetry"]
  end
  gw -->|"gateway MI: Foundry User"| fdy
  gw -->|"OTLP: Metrics Publisher"| found
  fdy -->|"project connection"| found
  stacks -. "state" .-> state
  dom["domain/waterdown (006-008)<br/>tools, agents, app"] -.->|"call aliases with own identity"| gw
```

| Stack | State key | Depends on | Fixed cost |
|---|---|---|---|
| `platform/bootstrap` | local | nothing | storage only |
| `platform/foundation` | `platform-foundation.tfstate` | bootstrap | none (budget, policy, pay-per-GB logs) |
| `platform/foundry` | `platform-foundry.tfstate` | foundation | none (models pay per token) |
| `platform/ai-gateway` | `platform-ai-gateway.tfstate` | foundation, foundry | gateway from 2027-01-01 (unverified, spec 004) |

**Checks on every change:** module tests and Rego rule tests (`scripts/check.sh`), a plan of each stack checked by
the compliance rules (`policy/terraform`), then smoke tests after each apply (`tests/smoke`).
