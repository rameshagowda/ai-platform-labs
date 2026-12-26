# AIL-005: model deployments pin a version and never auto-upgrade (upgrades come by PR).
package main

import data.lib
import rego.v1

deny contains msg if {
	some rc in lib.changes
	rc.type == "azurerm_cognitive_deployment"
	rc.change.after.version_upgrade_option != "NoAutoUpgrade"
	not lib.excepted("AIL-005", rc.address)
	msg := sprintf("AIL-005 %s: version_upgrade_option must be NoAutoUpgrade", [rc.address])
}

deny contains msg if {
	some rc in lib.changes
	rc.type == "azurerm_cognitive_deployment"
	some m in rc.change.after.model
	object.get(m, "version", "") == ""
	not lib.excepted("AIL-005", rc.address)
	msg := sprintf("AIL-005 %s: model version must be pinned", [rc.address])
}
