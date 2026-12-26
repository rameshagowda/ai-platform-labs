output "client_id" {
  description = "Application (client) id for azure/login."
  value       = azuread_application.this.client_id
}
output "service_principal_object_id" {
  description = "Object id used for role assignments."
  value       = azuread_service_principal.this.object_id
}
output "subjects" {
  description = "Trusted OIDC subjects."
  value       = [for c in azuread_application_federated_identity_credential.environment : c.subject]
}
