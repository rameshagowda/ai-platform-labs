variable "name" {
  description = "Storage account name (3-24 lowercase letters/digits, globally unique)."
  type        = string
  validation {
    condition     = can(regex("^[a-z0-9]{3,24}$", var.name))
    error_message = "name must be 3-24 lowercase letters or digits."
  }
}
variable "resource_group_name" {
  description = "Existing resource group for the account."
  type        = string
}
variable "location" {
  description = "Azure region."
  type        = string
}
variable "container_name" {
  description = "Blob container that holds state files."
  type        = string
  default     = "tfstate"
}
variable "soft_delete_days" {
  description = "Blob and container soft-delete retention in days."
  type        = number
  default     = 14
  validation {
    condition     = var.soft_delete_days >= 7 && var.soft_delete_days <= 365
    error_message = "soft_delete_days must be 7-365."
  }
}
variable "data_contributor_principal_ids" {
  description = "Map of label => principal object id that get Storage Blob Data Contributor on the account."
  type        = map(string)
  default     = {}
}
variable "data_reader_principal_ids" {
  description = "Map of label => principal object id that get Storage Blob Data Reader on the account (read state, no writes or locks)."
  type        = map(string)
  default     = {}
  validation {
    condition     = length(setintersection(keys(var.data_reader_principal_ids), keys(var.data_contributor_principal_ids))) == 0
    error_message = "A label cannot be both a data reader and a data contributor."
  }
}
variable "tags" {
  description = "Tags applied to every resource. Must include project."
  type        = map(string)
  validation {
    condition     = contains(keys(var.tags), "project")
    error_message = "tags must include a 'project' key."
  }
}
