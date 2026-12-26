# foundry

Microsoft Foundry on an AI Services account: **Entra-only** (`local_auth_enabled = false`, custom subdomain),
one project with a managed identity, model deployments from a map (version pinned, `NoAutoUpgrade`, one content
filter), the project's App Insights connection (project managed identity, as the portal creates it), and data-plane
roles at **project** scope from a map.

- Public network access stays on: this lab has no private networking. Revisit with the landing-zone topic.
- Purge on destroy is a provider setting in the root (`features.cognitive_account.purge_soft_delete_on_destroy`).
- The App Insights connection uses azapi (`2025-06-01`) because azurerm 5.16 has no `AppInsights` connection category.
- Roles for the gateway (004) and agents (007) are granted in those stacks, next to what needs them.

Tests (`terraform test`, mocked): Entra-only account, pinned versions and no auto-upgrade, role scope = project,
input validation (name, empty deployments, owner roles refused, project tag).
