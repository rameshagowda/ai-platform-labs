# AIL-004: stacks never grant privileged roles (Owner-level rights stay in bootstrap, applied locally).
package main

import data.lib
import rego.v1

privileged_names := {"Owner", "Contributor", "User Access Administrator", "Role Based Access Control Administrator"}

# Built-in role definition ids of the same roles.
privileged_ids := {
	"8e3af657-a8ff-443c-a75c-2fe8c4bcb635",
	"b24988ac-6180-42a0-ab88-20f7382dd24c",
	"18d7d88d-d35e-4fb5-a5c3-7773c20a72d9",
	"f58310d9-a9f6-439a-9e8d-f62e7b41a168",
}

privileged(after) if after.role_definition_name in privileged_names

privileged(after) if {
	is_string(after.role_definition_id)
	some id in privileged_ids
	endswith(lower(after.role_definition_id), id)
}

deny contains msg if {
	some rc in lib.changes
	rc.type == "azurerm_role_assignment"
	privileged(rc.change.after)
	not lib.excepted("AIL-004", rc.address)
	msg := sprintf("AIL-004 %s: privileged role assignment not allowed in stacks", [rc.address])
}
