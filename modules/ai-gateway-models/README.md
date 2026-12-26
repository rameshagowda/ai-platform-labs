# ai-gateway-models

What an AI Gateway serves, on its `default` workspace (all azapi `2026-11-01`):

- one **Foundry model provider** that signs in with the gateway's managed identity (no key);
- one **gateway model** per Foundry deployment, version pinned;
- **aliases**, the names callers send in `model`: fixed (`fast`), weighted with session affinity on a header
  (`llm-router`), or auto selection by objective (`auto`). The module writes the same `selectionOrder` the portal does;
- the gateway-wide **rate limit** per caller identity, as a PATCH of the workspace's `policies` (the workspace is created
  by the service; declaring it would replace it);
- **AI Gateway Models User** for named principals at **alias** scope only.

Tests (`terraform test`, mocked): alias bodies for each routing style, no key in the provider, role scope = alias,
rate limit, and validation (unknown backend or alias, bad objective, affinity + auto together, bad GUID).
