variable "subscription_id" {
  description = "Subscription the baseline is assigned to."
  type        = string
  validation {
    condition     = can(regex("^[0-9a-f-]{36}$", var.subscription_id))
    error_message = "subscription_id must be a GUID."
  }
}
variable "mode" {
  description = "Audit reports only; Deny blocks non-compliant changes. Start with Audit."
  type        = string
  default     = "Audit"
  validation {
    condition     = contains(["Audit", "Deny"], var.mode)
    error_message = "mode must be Audit or Deny."
  }
}
variable "allowed_locations" {
  description = "Regions resources may be created in."
  type        = list(string)
  default     = ["canadaeast", "canadacentral"]
  validation {
    condition     = length(var.allowed_locations) > 0
    error_message = "At least one location is required."
  }
}
variable "required_tag" {
  description = "Tag every resource group must carry."
  type        = string
  default     = "project"
}
variable "name_prefix" {
  description = "Prefix for assignment names."
  type        = string
  default     = "ailab"
}
