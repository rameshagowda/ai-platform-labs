# bootstrap (run locally, once)

Creates the Terraform state account and the GitHub OIDC identity. GitHub Actions cannot run this step:
it signs in with the identity this step creates. Everything after bootstrap is applied from GitHub Actions.

```
az login
echo "subscription_id = \"$(az account show --query id -o tsv)\"" > terraform.tfvars
terraform init
terraform plan -out bootstrap.tfplan     # expect 11 to add
terraform apply bootstrap.tfplan
terraform output github_variables        # copy into GitHub repo variables
```

State is local (`terraform.tfstate`, git-ignored). Keep a safe copy until it is moved into the state account.
Re-run only to change bootstrap itself (for example, add a GitHub environment).
