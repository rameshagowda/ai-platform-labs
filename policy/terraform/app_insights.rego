# AIL-006: Application Insights is workspace-based (one Log Analytics sink).
package main

import data.lib
import rego.v1

deny contains msg if {
	some rc in lib.changes
	lib.azapi_type(rc) == "Microsoft.Insights/components"
	props := rc.change.after.body.properties
	not workspace_based(props, object.get(rc.change, ["after_unknown", "body", "properties"], {}))
	not lib.excepted("AIL-006", rc.address)
	msg := sprintf("AIL-006 %s: App Insights must be workspace-based (IngestionMode LogAnalytics + WorkspaceResourceId)", [rc.address])
}

deny contains msg if {
	some rc in lib.changes
	rc.type == "azurerm_application_insights"
	object.get(rc.change.after, "workspace_id", null) == null
	not object.get(rc.change, ["after_unknown", "workspace_id"], false) # unknown until apply = set
	not lib.excepted("AIL-006", rc.address)
	msg := sprintf("AIL-006 %s: App Insights must be workspace-based (workspace_id)", [rc.address])
}

workspace_based(props, unknown) if {
	props.IngestionMode == "LogAnalytics"
	has_workspace(props, unknown)
}

has_workspace(props, _) if props.WorkspaceResourceId != ""

# A workspace id created in the same plan is unknown until apply.
has_workspace(_, unknown) if unknown.WorkspaceResourceId == true
