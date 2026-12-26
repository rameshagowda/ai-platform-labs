output "assignment_ids" {
  description = "Policy assignment ids by key."
  value       = { for k, a in azurerm_subscription_policy_assignment.this : k => a.id }
}
