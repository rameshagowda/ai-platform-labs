# Working in ai-platform-labs

This repo follows GitHub Spec Kit. Principles: `.specify/memory/constitution.md` (wins on conflict).
Each feature = `specs/NNN-name/` with spec.md (what/why), plan.md (how + constitution check), tasks.md.
No code without an approved spec and plan for it. Detail: `docs/engineering-standards.md`.

## Project rules
- Fictional company (Waterdown Mutual), synthetic data only. Nothing from any employer's systems, data or branding.
- Never commit real keys, secrets, subscription/tenant ids or tfvars. Placeholders only (`*.tfvars.example`).
- Tag every Azure resource `project=ailab1` (+ `layer`, `managed_by=terraform`).
- Keep the split: `platform/` (gateway, models, monitoring, identities, IaC) vs `domain/<name>/` (agents, tools, data, prompts, apps).
- Terraform is the IaC. Shell/PowerShell only for gaps Terraform cannot cover (say why in a comment).

## Code rules
- Reusable code goes in `modules/<name>/` (versions.tf, variables.tf with descriptions + validation, main.tf, outputs.tf, README.md, tests/*.tftest.hcl). No provider blocks in modules.
- Root stacks (`platform/*`, `domain/*`) stay thin: compose modules, own the provider config and backend.
- Secure by default: Entra-only data planes (local auth / shared keys off), TLS 1.2, least-privilege roles at the narrowest scope.
- Every module change comes with `terraform test` cases (mocked providers) for its security settings and input validation.
- Scanner exceptions go in `.trivyignore` with a reason and a date, never silently.
- Pin providers in roots (`~>`), ranges in modules; pin GitHub Actions by commit SHA.

## Before you say a change is done
- `bash scripts/check.sh` passes (fmt, validate, tests, tflint, trivy).
- Workflows never run `apply` on `pull_request`; apply needs a manual run in a protected environment.
- Update `docs/rebuild-plan.md` if the step list changed.

## Working style with the owner
- Small PRs, one step each; the owner reviews every PR and runs plan/apply themselves first.
- Explain new Azure products (AI Gateway, Foundry hosted agents); skip fundamentals.
- Verify current facts (API versions, provider versions, prices) and flag anything unverified.
