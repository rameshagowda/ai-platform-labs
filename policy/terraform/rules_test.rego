# Rule tests: each rule denies a bad example and allows a good one. Run: conftest verify.
package main

import rego.v1

tags_ok := {"project": "ailab1", "layer": "platform", "managed_by": "terraform"}

plan(rcs) := {"resource_changes": rcs}

rc(type, address, after) := {"address": address, "type": type, "mode": "managed", "change": {"actions": ["create"], "after": after, "after_unknown": {}}}

has(code) if {
	some m in deny
	startswith(m, code)
}

# AIL-001 tags
test_tags_missing_denied if {
	has("AIL-001") with input as plan([rc("azurerm_resource_group", "azurerm_resource_group.x", {"location": "canadaeast", "tags": {"project": "ailab1"}})])
}

test_tags_null_denied if {
	has("AIL-001") with input as plan([rc("azurerm_resource_group", "azurerm_resource_group.x", {"location": "canadaeast", "tags": null})])
}

test_tags_ok_allowed if {
	not has("AIL-001") with input as plan([rc("azurerm_resource_group", "azurerm_resource_group.x", {"location": "canadaeast", "tags": tags_ok})])
}

test_untaggable_azapi_child_allowed if {
	not has("AIL-001") with input as plan([rc("azapi_resource", "azapi_resource.c", {"type": "Microsoft.CognitiveServices/accounts/projects/connections@2025-06-01", "tags": null})])
}

test_resource_without_tags_argument_allowed if {
	not has("AIL-001") with input as plan([rc("azurerm_role_assignment", "azurerm_role_assignment.r", {"role_definition_name": "Foundry User"})])
}

test_deletes_ignored if {
	not has("AIL-001") with input as plan([{"address": "azurerm_resource_group.old", "type": "azurerm_resource_group", "mode": "managed", "change": {"actions": ["delete"], "after": null}}])
}

# AIL-002 local auth / shared keys
test_cognitive_local_auth_denied if {
	has("AIL-002") with input as plan([rc("azurerm_cognitive_account", "a", {"local_auth_enabled": true, "tags": tags_ok})])
}

test_cognitive_entra_only_allowed if {
	not has("AIL-002") with input as plan([rc("azurerm_cognitive_account", "a", {"local_auth_enabled": false, "tags": tags_ok})])
}

test_storage_shared_key_denied if {
	has("AIL-002") with input as plan([rc("azurerm_storage_account", "s", {"shared_access_key_enabled": true, "tags": tags_ok})])
}

# AIL-003 regions
test_region_denied if {
	has("AIL-003") with input as plan([rc("azurerm_resource_group", "g", {"location": "East US", "tags": tags_ok})])
}

test_region_allowed if {
	not has("AIL-003") with input as plan([rc("azurerm_resource_group", "g", {"location": "Canada East", "tags": tags_ok})])
}

# AIL-004 privileged roles
test_owner_by_name_denied if {
	has("AIL-004") with input as plan([rc("azurerm_role_assignment", "r", {"role_definition_name": "Owner"})])
}

test_owner_by_id_denied if {
	has("AIL-004") with input as plan([rc("azurerm_role_assignment", "r", {"role_definition_id": "/subscriptions/x/providers/Microsoft.Authorization/roleDefinitions/8e3af657-a8ff-443c-a75c-2fe8c4bcb635"})])
}

test_least_privilege_allowed if {
	not has("AIL-004") with input as plan([rc("azurerm_role_assignment", "r", {"role_definition_name": "Foundry User"})])
}

# AIL-005 models
test_auto_upgrade_denied if {
	has("AIL-005") with input as plan([rc("azurerm_cognitive_deployment", "d", {"version_upgrade_option": "OnceNewDefaultVersionAvailable", "model": [{"name": "gpt-5-nano", "version": "2025-08-07"}]})])
}

test_unpinned_version_denied if {
	has("AIL-005") with input as plan([rc("azurerm_cognitive_deployment", "d", {"version_upgrade_option": "NoAutoUpgrade", "model": [{"name": "gpt-5-nano", "version": ""}]})])
}

test_pinned_allowed if {
	not has("AIL-005") with input as plan([rc("azurerm_cognitive_deployment", "d", {"version_upgrade_option": "NoAutoUpgrade", "model": [{"name": "gpt-5-nano", "version": "2025-08-07"}]})])
}

# AIL-006 App Insights
test_classic_app_insights_denied if {
	has("AIL-006") with input as plan([rc("azapi_resource", "ai", {"type": "Microsoft.Insights/components@2020-02-02", "tags": tags_ok, "body": {"properties": {"IngestionMode": "ApplicationInsights"}}})])
}

test_workspace_unknown_until_apply_allowed if {
	not has("AIL-006") with input as plan([{"address": "ai", "type": "azapi_resource", "mode": "managed", "change": {"actions": ["create"], "after": {"type": "Microsoft.Insights/components@2020-02-02", "tags": tags_ok, "body": {"properties": {"IngestionMode": "LogAnalytics"}}}, "after_unknown": {"body": {"properties": {"WorkspaceResourceId": true}}}}}])
}

# Exceptions
test_exception_silences_until_expiry if {
	not has("AIL-003") with input as plan([rc("azurerm_resource_group", "g", {"location": "eastus", "tags": tags_ok})])
		with data.exceptions as [{"rule": "AIL-003", "address": "g", "reason": "test", "expires": "2200-01-01"}]
}

test_expired_exception_ignored if {
	has("AIL-003") with input as plan([rc("azurerm_resource_group", "g", {"location": "eastus", "tags": tags_ok})])
		with data.exceptions as [{"rule": "AIL-003", "address": "g", "reason": "test", "expires": "2020-01-01"}]
}

# AIL-001 gateway children take no tags
test_gateway_alias_untagged_allowed if {
	not has("AIL-001") with input as plan([rc("azapi_resource", "azapi_resource.a", {"type": "Microsoft.ApiManagement/aigateways/workspaces/aliases@2026-11-01", "tags": null})])
}

# AIL-007 gateway local auth
gw(props) := rc("azapi_resource", "azapi_resource.gw", {"type": "Microsoft.ApiManagement/aigateways@2026-11-01", "tags": tags_ok, "body": {"properties": props}})

test_gateway_keys_denied if {
	has("AIL-007") with input as plan([gw({"disableLocalAuth": false})])
}

test_gateway_keys_unset_denied if {
	has("AIL-007") with input as plan([gw({})])
}

test_gateway_entra_only_allowed if {
	not has("AIL-007") with input as plan([gw({"disableLocalAuth": true})])
}

# AIL-008 payload capture
exporter(props) := rc("azapi_resource", "azapi_resource.x", {"type": "Microsoft.ApiManagement/aigateways/workspaces/telemetryExporters@2026-11-01", "tags": null, "body": {"properties": props}})

test_payload_capture_denied if {
	has("AIL-008") with input as plan([exporter({"payloadCapture": true})])
}

test_payload_capture_off_allowed if {
	not has("AIL-008") with input as plan([exporter({"payloadCapture": false})])
}
