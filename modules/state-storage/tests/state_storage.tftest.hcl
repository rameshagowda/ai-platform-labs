mock_provider "azurerm" {}

variables {
  name                = "sttfailabstest1"
  resource_group_name = "rg-test"
  location            = "canadaeast"
  tags                = { project = "ailab1" }
  data_contributor_principal_ids = {
    operator = "11111111-1111-1111-1111-111111111111"
  }
}

run "security_baseline" {
  command = plan
  assert {
    condition     = azurerm_storage_account.this.shared_access_key_enabled == false
    error_message = "shared keys must be disabled"
  }
  assert {
    condition     = azurerm_storage_account.this.allow_nested_items_to_be_public == false
    error_message = "public blobs must be disabled"
  }
  assert {
    condition     = azurerm_storage_account.this.min_tls_version == "TLS1_2"
    error_message = "TLS 1.2 minimum"
  }
  assert {
    condition     = azurerm_storage_account.this.blob_properties[0].versioning_enabled == true
    error_message = "versioning must be on for state recovery"
  }
  assert {
    condition     = azurerm_storage_container.state.container_access_type == "private"
    error_message = "state container must be private"
  }
}

run "requires_project_tag" {
  command = plan
  variables {
    tags = { owner = "x" }
  }
  expect_failures = [var.tags]
}

run "rejects_bad_name" {
  command = plan
  variables {
    name = "Bad_Name"
  }
  expect_failures = [var.name]
}
