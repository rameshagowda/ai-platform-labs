#!/usr/bin/env bash
# Smoke test for platform/foundry, run in platform/foundry after apply.
source "$(dirname "$0")/lib.sh"
header foundry
ACCOUNT_ID=$(terraform output -raw account_id)
NAME=$(terraform output -raw account_name)
PROJECT_ID=$(terraform output -raw project_id)
PROJECT=${PROJECT_ID##*/}

check "$NAME: local auth disabled (no API keys)" \
  test "$(az resource show --ids "$ACCOUNT_ID" --query properties.disableLocalAuth -o tsv)" = true
check "owner has Foundry User at project scope" \
  test "$(az role assignment list --scope "$PROJECT_ID" --query "length([?roleDefinitionName=='Foundry User' && principalId=='${TF_VAR_owner_principal_id}'])" -o tsv)" = 1

# Model calls need a data-plane role for this identity (smoke_principal_id); skip cleanly without it.
if [ -n "${TF_VAR_smoke_principal_id:-}" ]; then
  TOKEN=$(az account get-access-token --scope https://ai.azure.com/.default --query accessToken -o tsv)
  for d in $(terraform output -json deployment_names | jq -r '.[]'); do
    check "model $d answers an Entra-authenticated call" bash -c "
      curl -sf --max-time 60 'https://${NAME}.services.ai.azure.com/api/projects/${PROJECT}/openai/v1/responses' \
        -H 'Authorization: Bearer ${TOKEN}' -H 'Content-Type: application/json' \
        -d '{\"model\":\"$d\",\"input\":\"Reply with OK\"}' | jq -e '.output | length > 0'"
  done
else
  echo "| ⏭️ | model calls skipped: SMOKE principal not configured |" >> "$SUMMARY"
fi
finish
