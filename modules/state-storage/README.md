# state-storage
Terraform state account: Entra-only (shared keys off, OAuth default), private container, TLS 1.2, infrastructure
encryption, blob versioning + soft delete, `prevent_destroy`. Grants Storage Blob Data Contributor to the given principals.
Tests: `terraform test` (mocked provider). Accepted scanner findings: see `/.trivyignore`.
