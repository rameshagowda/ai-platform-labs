#!/usr/bin/env bash
# Smoke test for platform/foundation, run in platform/foundation after apply.
source "$(dirname "$0")/lib.sh"
header foundation
RG=$(terraform output -raw resource_group_name)
AI_ID=$(terraform output -raw app_insights_id)

check "RG $RG has tags project/layer/managed_by" \
  test "$(az group show -n "$RG" --query 'length([tags.project, tags.layer, tags.managed_by][?@ != null])' -o tsv)" = 3
check "App Insights is workspace-based" \
  test "$(az resource show --ids "$AI_ID" --query properties.IngestionMode -o tsv)" = LogAnalytics
check "4 ailab policy assignments exist" \
  test "$(az policy assignment list --query "length([?starts_with(name, 'ailab-')])" -o tsv)" = 4
finish
