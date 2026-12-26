# foundation
Platform resource group `rg-ailab-platform`, Log Analytics + App Insights (OTLP on), four Audit-mode Azure Policy
assignments at subscription scope, a monthly budget alert, and blob logs for the state account.

Applied by GitHub Actions (`platform` workflow, approval required). Local plan for learning:
```
terraform init -backend-config=resource_group_name=$TFSTATE_RESOURCE_GROUP \
  -backend-config=storage_account_name=$TFSTATE_STORAGE_ACCOUNT -backend-config=container_name=tfstate
terraform plan        # uses terraform.tfvars (copy from .example; git-ignored)
```
