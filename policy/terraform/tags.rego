# AIL-001: every taggable resource carries project, layer and managed_by.
package main

import data.lib
import rego.v1

required_tags := {"project", "layer", "managed_by"}

# azapi child types that take no tags.
untaggable_azapi := {
	"Microsoft.CognitiveServices/accounts/projects/connections",
	"Microsoft.ApiManagement/aigateways/workspaces/modelProviders",
	"Microsoft.ApiManagement/aigateways/workspaces/modelProviders/models",
	"Microsoft.ApiManagement/aigateways/workspaces/aliases",
	"Microsoft.ApiManagement/aigateways/workspaces/telemetryExporters",
}

taggable(rc) if {
	rc.type != "azapi_resource"
	"tags" in object.keys(rc.change.after)
}

taggable(rc) if {
	rc.type == "azapi_resource"
	not lib.azapi_type(rc) in untaggable_azapi
}

tag_keys(rc) := {k | some k, _ in rc.change.after.tags} if is_object(rc.change.after.tags)

tag_keys(rc) := set() if not is_object(rc.change.after.tags)

deny contains msg if {
	some rc in lib.changes
	taggable(rc)
	missing := required_tags - tag_keys(rc)
	count(missing) > 0
	not lib.excepted("AIL-001", rc.address)
	msg := sprintf("AIL-001 %s: missing tags %v", [rc.address, sort(missing)])
}
