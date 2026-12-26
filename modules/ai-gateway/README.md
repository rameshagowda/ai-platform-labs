# ai-gateway

An Azure AI Gateway (`Microsoft.ApiManagement/aigateways@2026-11-01`, via azapi) with a system-assigned identity and
**key access off** (`disableLocalAuth = true`): callers need an Entra token for `https://ai.gateway.azure.com/.default`
and a role on the alias or tool server they call. The gateway's identity gets **Foundry User** on each Foundry account
it calls, and nothing wider.

- Create timeout 60 minutes: activation can outlast azapi's 30-minute default.
- Public endpoint: this lab has no private networking. Revisit with the landing-zone topic.
- Models, aliases and the rate limit are in `ai-gateway-models`; telemetry in `ai-gateway-telemetry`.

Tests (`terraform test`, mocked): local auth off, identity on, Foundry User only on the given accounts, input validation.
