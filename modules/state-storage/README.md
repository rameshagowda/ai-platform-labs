# state-storage
Terraform state account: Entra-only (shared keys off, OAuth default), private container, TLS 1.2, infrastructure
encryption, blob versioning + soft delete, `prevent_destroy`. Grants Storage Blob Data Contributor (`data_contributor_principal_ids`) or Reader (`data_reader_principal_ids`, for plan-only identities) to the given principals.
Tests: `terraform test` (mocked provider). Accepted scanner findings: see `/.trivyignore`.
