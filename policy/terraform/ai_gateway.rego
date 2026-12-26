# AIL-007: an AI Gateway is Entra only (no API keys).
# AIL-008: gateway telemetry never captures prompt or response bodies.
package main

import data.lib
import rego.v1

deny contains msg if {
	some rc in lib.changes
	lib.azapi_type(rc) == "Microsoft.ApiManagement/aigateways"
	object.get(rc.change.after, ["body", "properties", "disableLocalAuth"], false) != true
	not lib.excepted("AIL-007", rc.address)
	msg := sprintf("AIL-007 %s: disableLocalAuth must be true (Entra only)", [rc.address])
}

deny contains msg if {
	some rc in lib.changes
	lib.azapi_type(rc) == "Microsoft.ApiManagement/aigateways/workspaces/telemetryExporters"
	object.get(rc.change.after, ["body", "properties", "payloadCapture"], true) != false
	not lib.excepted("AIL-008", rc.address)
	msg := sprintf("AIL-008 %s: payloadCapture must be false", [rc.address])
}
