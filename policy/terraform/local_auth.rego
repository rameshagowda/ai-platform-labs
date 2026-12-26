# AIL-002: data planes are Entra-only. No API keys on AI Services, no shared keys on storage.
package main

import data.lib
import rego.v1

deny contains msg if {
	some rc in lib.changes
	rc.type == "azurerm_cognitive_account"
	rc.change.after.local_auth_enabled != false
	not lib.excepted("AIL-002", rc.address)
	msg := sprintf("AIL-002 %s: local_auth_enabled must be false (Entra only)", [rc.address])
}

deny contains msg if {
	some rc in lib.changes
	rc.type == "azurerm_storage_account"
	rc.change.after.shared_access_key_enabled != false
	not lib.excepted("AIL-002", rc.address)
	msg := sprintf("AIL-002 %s: shared_access_key_enabled must be false (Entra only)", [rc.address])
}
