# AIL-003: resources only in the allowed regions (same list as the Azure Policy in foundation).
package main

import data.lib
import rego.v1

allowed_locations := {"canadaeast", "canadacentral", "global"}

normalize(l) := lower(replace(l, " ", ""))

deny contains msg if {
	some rc in lib.changes
	loc := rc.change.after.location
	is_string(loc)
	not normalize(loc) in allowed_locations
	not lib.excepted("AIL-003", rc.address)
	msg := sprintf("AIL-003 %s: location %q not allowed", [rc.address, loc])
}
