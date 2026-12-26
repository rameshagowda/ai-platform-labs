# Constitution guardrails as built-in Azure Policy assignments at subscription scope.
# Definition ids checked 2026-12-26 against github.com/Azure/azure-policy (built-in-policies/policyDefinitions).
locals {
  scope = "/subscriptions/${var.subscription_id}"
  definitions = {
    allowed_locations = {
      id      = "/providers/Microsoft.Authorization/policyDefinitions/e56962a6-4747-49cd-b67b-bf8b01975c4c" # Allowed locations
      display = "Allowed locations"
      params  = { listOfAllowedLocations = { value = var.allowed_locations }, effect = { value = var.mode } }
      enforce = true
    }
    rg_require_tag = {
      id      = "/providers/Microsoft.Authorization/policyDefinitions/96670d01-0a4d-4649-9c89-2d3abc0a5025" # Require a tag on resource groups (deny-only)
      display = "Require '${var.required_tag}' tag on resource groups"
      params  = { tagName = { value = var.required_tag } }
      enforce = var.mode == "Deny" # deny-only definition: DoNotEnforce = report without blocking
    }
    ai_services_no_keys = {
      id      = "/providers/Microsoft.Authorization/policyDefinitions/71ef260a-8f18-47b7-abcb-62d0673d94dc" # Azure AI Services resources should have key access disabled
      display = "Azure AI Services key access disabled"
      params  = { effect = { value = var.mode } }
      enforce = true
    }
    storage_no_shared_key = {
      id      = "/providers/Microsoft.Authorization/policyDefinitions/8c6a50c6-9ffd-4ae7-986f-5fa6111f9a54" # Storage accounts should prevent shared key access
      display = "Storage shared key access disabled"
      params  = { effect = { value = var.mode } }
      enforce = true
    }
  }
}

resource "azurerm_subscription_policy_assignment" "this" {
  for_each             = local.definitions
  name                 = "${var.name_prefix}-${replace(each.key, "_", "-")}"
  display_name         = "${var.name_prefix}: ${each.value.display}"
  description          = "Constitution guardrail (ai-platform-labs, managed by Terraform)."
  subscription_id      = local.scope
  policy_definition_id = each.value.id
  parameters           = jsonencode(each.value.params)
  enforce              = each.value.enforce
}
