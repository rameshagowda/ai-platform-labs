mock_provider "azurerm" {}
mock_provider "azapi" {}

variables {
  gateway_id         = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.ApiManagement/aigateways/aigw-test"
  foundry_account_id = "/subscriptions/00000000-0000-0000-0000-000000000000/resourceGroups/rg-test/providers/Microsoft.CognitiveServices/accounts/foundry-test"
  foundry_endpoint   = "https://foundry-test.cognitiveservices.azure.com"
  models = {
    "gpt-5-nano"   = { deployment = "gpt-5-nano", version = "2025-08-07" }
    "gpt-5-4-nano" = { deployment = "gpt-5.4-nano", version = "2026-03-17" }
  }
  aliases = {
    fast       = { backends = [{ model = "gpt-5-nano" }] }
    llm-router = { backends = [{ model = "gpt-5-nano", weight = 1, priority = 0 }, { model = "gpt-5-4-nano", weight = 1, priority = 0 }], session_affinity_header = "session-id" }
    auto       = { backends = [{ model = "gpt-5-nano", weight = 1, priority = 0 }, { model = "gpt-5-4-nano", weight = 1, priority = 0 }], auto_selection = "Quality" }
  }
  alias_users = {
    owner = { principal_id = "00000000-0000-0000-0000-000000000001", aliases = ["fast", "auto"] }
  }
}

run "provider_uses_gateway_identity" {
  command = plan
  assert {
    condition     = azapi_resource.provider.body.properties.authentication.managedIdentity.resource == "https://cognitiveservices.azure.com/" && azapi_resource.provider.body.properties.foundry.endpoint.url == "https://foundry-test.cognitiveservices.azure.com/"
    error_message = "provider signs in with the gateway identity; endpoint normalized with a trailing slash"
  }
}

run "models_point_at_deployments" {
  command = plan
  assert {
    condition     = azapi_resource.model["gpt-5-4-nano"].body.properties.deployment.resourceId == "${var.foundry_account_id}/deployments/gpt-5.4-nano" && azapi_resource.model["gpt-5-4-nano"].body.properties.deployment.modelVersion == "2026-03-17"
    error_message = "gateway model maps to the dotted deployment name with a pinned version"
  }
}

run "alias_routing_styles" {
  command = plan
  assert {
    condition     = jsonencode(azapi_resource.alias["fast"].body.properties.selectionOrder) == jsonencode(["priority"]) && length(azapi_resource.alias["fast"].body.properties.backendModels) == 1
    error_message = "fixed alias: one backend, priority order"
  }
  assert {
    condition     = jsonencode(azapi_resource.alias["llm-router"].body.properties.selectionOrder) == jsonencode(["sessionBackendPreference", "priority"]) && strcontains(azapi_resource.alias["llm-router"].body.properties.sessionBackendPreference.key, "request.headers['session-id']")
    error_message = "llm-router: session affinity on the session-id header"
  }
  assert {
    condition     = azapi_resource.alias["auto"].body.properties.autoModelSelection.objective == "Quality" && azapi_resource.alias["auto"].body.properties.backendModels[1].selectorModelName == "gpt-5.4-nano"
    error_message = "auto: Quality objective, selector names on backends"
  }
}

run "rate_limit_per_identity" {
  command = plan
  assert {
    condition     = azapi_update_resource.workspace_policies.body.properties.policies[0].count == 100 && azapi_update_resource.workspace_policies.body.properties.policies[0].period == "PT120S" && jsonencode(azapi_update_resource.workspace_policies.body.properties.policies[0].counterKey) == jsonencode(["identity"])
    error_message = "100 requests per 120 s per caller identity (as built)"
  }
}

run "models_user_at_alias_scope" {
  command = plan
  assert {
    condition     = length(azurerm_role_assignment.alias_user) == 2 && endswith(azurerm_role_assignment.alias_user["owner/fast"].role_definition_id, "/a6b68e3d-a1f0-4c60-8678-237c050cf4ea")
    error_message = "one AI Gateway Models User grant per listed alias"
  }
}

run "rejects_unknown_backend" {
  command = plan
  variables {
    aliases     = { x = { backends = [{ model = "nope" }] } }
    alias_users = {}
  }
  expect_failures = [var.aliases]
}

run "rejects_unknown_alias_grant" {
  command = plan
  variables {
    alias_users = { owner = { principal_id = "00000000-0000-0000-0000-000000000001", aliases = ["nope"] } }
  }
  expect_failures = [var.alias_users]
}

run "rejects_bad_objective" {
  command = plan
  variables {
    aliases     = { a = { backends = [{ model = "gpt-5-nano" }], auto_selection = "Cheapest" } }
    alias_users = {}
  }
  expect_failures = [var.aliases]
}

run "rejects_affinity_with_auto" {
  command = plan
  variables {
    aliases     = { a = { backends = [{ model = "gpt-5-nano" }], auto_selection = "Cost", session_affinity_header = "session-id" } }
    alias_users = {}
  }
  expect_failures = [var.aliases]
}

run "rejects_unpinned_model" {
  command = plan
  variables {
    models      = { "gpt-5-nano" = { deployment = "gpt-5-nano", version = "" } }
    aliases     = { fast = { backends = [{ model = "gpt-5-nano" }] } }
    alias_users = {}
  }
  expect_failures = [var.models]
}
