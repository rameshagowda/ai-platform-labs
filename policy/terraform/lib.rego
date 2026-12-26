# Helpers shared by the rules. Input: `terraform show -json <planfile>`.
package lib

import rego.v1

# Resources this plan creates or updates (no deletes, no data sources).
changes contains rc if {
	some rc in input.resource_changes
	rc.mode == "managed"
	some action in rc.change.actions
	action in {"create", "update"}
}

# An exception from data.exceptions silences one rule for one address until it expires.
excepted(rule, address) if {
	some e in data.exceptions
	e.rule == rule
	e.address == address
	e.reason != ""
	time.now_ns() < time.parse_rfc3339_ns(sprintf("%sT00:00:00Z", [e.expires]))
}

# azapi type without the api version, e.g. "Microsoft.Insights/components".
azapi_type(rc) := split(rc.change.after.type, "@")[0] if rc.type == "azapi_resource"
