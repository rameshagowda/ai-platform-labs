variable "subscription_id" {
  description = "Target subscription id (TF_VAR_subscription_id from the AZURE_SUBSCRIPTION_ID variable)."
  type        = string
}
variable "location" {
  description = "Azure region."
  type        = string
  default     = "canadaeast"
}
variable "resource_group_name" {
  description = "Platform resource group."
  type        = string
  default     = "rg-ailab-platform"
}
variable "state_resource_group_name" {
  description = "Bootstrap resource group holding the state account (for its diagnostic setting)."
  type        = string
}
variable "state_storage_account_name" {
  description = "State storage account name (for its diagnostic setting)."
  type        = string
}
variable "policy_mode" {
  description = "Audit or Deny for the policy baseline."
  type        = string
  default     = "Audit"
}
variable "budget_amount" {
  description = "Monthly budget."
  type        = number
  default     = 100
}
variable "budget_contact_emails" {
  description = "Budget alert recipients (personal data: TF_VAR only, never committed)."
  type        = list(string)
  sensitive   = true
}
