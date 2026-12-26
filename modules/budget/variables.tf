variable "subscription_id" {
  description = "Subscription the budget watches."
  type        = string
}
variable "name" {
  description = "Budget name."
  type        = string
  default     = "ailab-monthly"
}
variable "amount" {
  description = "Monthly budget in the billing currency."
  type        = number
  default     = 100
  validation {
    condition     = var.amount > 0
    error_message = "amount must be positive."
  }
}
variable "thresholds" {
  description = "Percent of the budget (actual spend) that triggers an email."
  type        = list(number)
  default     = [50, 80, 100]
  validation {
    condition     = alltrue([for t in var.thresholds : t > 0 && t <= 1000])
    error_message = "thresholds must be 1-1000 percent."
  }
}
variable "start_date" {
  description = "First day of the first budget month, RFC3339 (must be the 1st of a month)."
  type        = string
  default     = "2026-12-01T00:00:00Z"
  validation {
    condition     = can(regex("^\\d{4}-\\d{2}-01T00:00:00Z$", var.start_date))
    error_message = "start_date must be the first of a month, e.g. 2026-12-01T00:00:00Z."
  }
}
variable "contact_emails" {
  description = "Who gets the alert. Personal data: pass via TF_VAR / GitHub variable, never commit."
  type        = list(string)
  sensitive   = true
  validation {
    condition     = length(var.contact_emails) > 0
    error_message = "At least one contact email is required."
  }
}
