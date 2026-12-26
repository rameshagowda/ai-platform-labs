#!/usr/bin/env bash
# Smoke test for platform/ai-gateway, run in platform/ai-gateway after apply.
source "$(dirname "$0")/lib.sh"
header ai-gateway
API="api-version=2026-11-01"
GW_ID=$(terraform output -raw gateway_id)
NAME=$(terraform output -raw gateway_name)
BASE=$(terraform output -raw models_base_url)
ARM="https://management.azure.com"

check "$NAME: local auth disabled (no API keys)" \
  test "$(az rest --method get --url "$ARM$GW_ID?$API" --query properties.disableLocalAuth -o tsv)" = true
check "telemetry exporter provisioned, payload capture off" \
  test "$(az rest --method get --url "$ARM$GW_ID/workspaces/default/telemetryExporters/appinsights?$API" --query "properties.provisioningState=='Succeeded' && properties.payloadCapture==\`false\`" -o tsv)" = true
check "rate limit per identity on the default workspace" \
  test "$(az rest --method get --url "$ARM$GW_ID/workspaces/default?$API" --query "length(properties.policies[?type=='requestRateLimit'])" -o tsv)" = 1

ALIASES=$(terraform output -json alias_names | jq -r '.[]')
for a in $ALIASES; do
  check "owner has AI Gateway Models User on alias $a" \
    test "$(az role assignment list --scope "$GW_ID/workspaces/default/aliases/$a" --query "length([?principalId=='${TF_VAR_owner_principal_id}'])" -o tsv)" = 1
done

# Alias calls need Models User for this identity (smoke_principal_id). New role grants can take a few minutes to
# reach the gateway, so each call is retried for up to 3 minutes before it counts as failed.
if [ -n "${TF_VAR_smoke_principal_id:-}" ]; then
  TOKEN=$(az account get-access-token --scope https://ai.gateway.azure.com/.default --query accessToken -o tsv)
  for a in $ALIASES; do
    check "alias $a answers an Entra-authenticated call" bash -c "
      for i in 1 2 3 4 5 6; do
        curl -sf --max-time 60 '$BASE/responses' -H 'Authorization: Bearer $TOKEN' -H 'Content-Type: application/json' \
          -d '{\"model\":\"$a\",\"input\":\"Reply with OK\"}' | jq -e '.output | length > 0' && exit 0
        sleep 30
      done
      exit 1"
  done
else
  echo "| ⏭️ | alias calls skipped: SMOKE principal not configured |" >> "$SUMMARY"
fi
finish
