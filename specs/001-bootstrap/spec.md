# Feature Specification: Bootstrap (state backend + GitHub OIDC)

**Feature Branch**: `001-bootstrap`
**Created**: 2026-12-23
**Status**: Draft (awaiting owner review)
**Input**: "Codify whatever we deployed on Azure so I can delete and redeploy everything whenever I need."

## User Scenarios & Testing *(mandatory)*

### User Story 1 - Safe home for Terraform state (Priority: P1)
As the platform owner, I can create one small, permanent place where every later stack keeps its Terraform state,
so that tearing down and rebuilding the platform never loses track of what exists.

**Why this priority**: every other feature (002-010) needs a remote backend first.
**Independent Test**: `terraform apply` in `platform/bootstrap`, then `terraform init` of any stack against the new
backend succeeds using only Entra sign-in.

**Acceptance Scenarios**:
1. **Given** an empty subscription, **When** the owner applies bootstrap, **Then** a storage account and private
   `tfstate` container exist in `rg-ai-labs-bootstrap`, tagged `project=ailab1, layer=bootstrap`.
2. **Given** the state account, **When** anyone tries shared-key or anonymous access, **Then** it is refused.
3. **Given** a state file is overwritten or deleted, **When** the owner checks blob versions, **Then** the previous
   version can be restored (versioning + 14-day soft delete).

### User Story 2 - GitHub deploys without secrets (Priority: P2)
As the platform owner, I want GitHub Actions in this repo to sign in to Azure with OIDC, so there is no client
secret to leak or rotate.

**Why this priority**: needed for the one-click workflows (feature 005), not for local runs.
**Independent Test**: a workflow job in environment `platform` runs `azure/login` with only client/tenant/subscription
ids and lists the resource group.

**Acceptance Scenarios**:
1. **Given** the app registration, **When** its credentials are listed, **Then** there are federated credentials only,
   no secret and no certificate.
2. **Given** a workflow from a fork, a PR, or a branch outside the `platform`/`domain` environments, **When** it
   requests a token, **Then** Entra refuses it (subject mismatch).

### User Story 3 - Owner grant is a conscious choice (Priority: P3)
As the platform owner, I can decide whether the GitHub identity gets Owner on the subscription.

**Independent Test**: plan with `grant_github_owner = false` shows no Owner assignment.

### Edge Cases
- Storage name collision: names carry a random 5-char suffix.
- Accidental `terraform destroy` of the state account: blocked by `prevent_destroy`.
- Bootstrap's own state is local: losing it means re-importing two resources; the backend data itself is safe.

## Requirements *(mandatory)*

### Functional Requirements
- **FR-001**: Create resource group `rg-ai-labs-bootstrap` in `canadaeast` (configurable).
- **FR-002**: Create a StorageV2 account with shared keys off, OAuth default, TLS 1.2, HTTPS only, infrastructure
  encryption, no public blobs, versioning, blob + container soft delete (7-365 days, default 14).
- **FR-003**: Create a private container `tfstate`.
- **FR-004**: Grant Storage Blob Data Contributor on the account to the operator and the GitHub identity.
- **FR-005**: Create an Entra app + service principal with federated credentials for
  `repo:<owner>@<owner_id>/<repo>@<repo_id>:environment:<env>` (GitHub immutable subject, default for repos created after 2026-07-15) for each configured environment; no other credential types.
- **FR-006**: Optionally grant Owner on the subscription to the GitHub identity (default on, flag `grant_github_owner`).
- **FR-007**: Output only non-secret values needed as GitHub repo variables.
- **FR-008**: Reject invalid inputs (subscription id not a GUID, bad storage name, missing `project` tag, empty
  environment list).

### Key Entities
- **State account**: holds one state file per stack (`<layer>.tfstate`).
- **GitHub OIDC identity**: the only non-human deployer.

## Success Criteria *(mandatory)*
- **SC-001**: `scripts/check.sh` passes (9 unit tests, tflint, Trivy with documented exceptions).
- **SC-002**: Plan on an empty subscription shows 11 to add, 0 to change, 0 to destroy.
- **SC-003**: Monthly cost under $2.
- **SC-004**: Zero secrets created or committed.

## Assumptions
- The owner runs bootstrap locally once with `az login` (Owner + rights to create app registrations; confirmed 2026-12-23).
- Entra ID Free is sufficient (no Conditional Access or PIM used).
- azurerm 5.16 / azuread 3.10 behaviour verified only through `terraform validate` + mocked tests; first real
  check is the owner's plan.
