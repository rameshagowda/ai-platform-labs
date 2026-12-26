# Terraform state storage: Entra-only (no shared keys), private, versioned, soft-delete protected.
resource "azurerm_storage_account" "this" {
  name                              = var.name
  resource_group_name               = var.resource_group_name
  location                          = var.location
  account_kind                      = "StorageV2"
  account_tier                      = "Standard"
  account_replication_type          = "LRS" # lab trade-off; use ZRS/GRS for real state
  min_tls_version                   = "TLS1_2"
  https_traffic_only_enabled        = true
  shared_access_key_enabled         = false
  default_to_oauth_authentication   = true
  allow_nested_items_to_be_public   = false
  public_network_access             = "Enabled" # GitHub-hosted runners need it; no IP list is stable for them
  infrastructure_encryption_enabled = true

  blob_properties {
    versioning_enabled = true
    delete_retention_policy {
      days = var.soft_delete_days
    }
    container_delete_retention_policy {
      days = var.soft_delete_days
    }
  }

  tags = var.tags

  lifecycle {
    prevent_destroy = true # losing state orphans every stack
  }
}

resource "azurerm_storage_container" "state" {
  name                  = var.container_name
  storage_account_id    = azurerm_storage_account.this.id
  container_access_type = "private"

  lifecycle {
    prevent_destroy = true # deleting the container deletes every stack's state
  }
}

resource "azurerm_role_assignment" "data_contributor" {
  for_each             = var.data_contributor_principal_ids
  scope                = azurerm_storage_account.this.id
  role_definition_name = "Storage Blob Data Contributor"
  principal_id         = each.value
  description          = "Terraform state access: ${each.key}"
}

resource "azurerm_role_assignment" "data_reader" {
  for_each             = var.data_reader_principal_ids
  scope                = azurerm_storage_account.this.id
  role_definition_name = "Storage Blob Data Reader"
  principal_id         = each.value
  description          = "Terraform state read-only access: ${each.key}"
}
