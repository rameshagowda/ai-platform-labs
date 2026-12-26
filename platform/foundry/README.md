# foundry
Microsoft Foundry for the platform: an Entra-only AI Services account, project `proj-ailab-agents`, the 3 model
deployments (versions pinned), the project's App Insights connection, and **Foundry User** on the project for the
owner. Reads `rg-ailab-platform` and App Insights from the foundation state. Destroy purges the account.

Needs GitHub variable `OWNER_PRINCIPAL_ID` (`az ad signed-in-user show --query id -o tsv`).
Optional `DEPLOY_PRINCIPAL_ID` (`az ad sp show --id <AZURE_CLIENT_ID> --query id -o tsv`): grants the deploy identity
Foundry User on the project so the post-apply smoke test can call each model.
Applied by GitHub Actions (`platform` workflow, stack `foundry`, approval required).
