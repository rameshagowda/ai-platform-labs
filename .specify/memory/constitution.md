# ai-platform-labs Constitution

Applies to every spec, plan, task and line of code in this repo. Detail lives in
`docs/engineering-standards.md`; this file holds the principles that cannot be traded away.

## Core Principles

### I. Platform and domain stay separate
`platform/` owns the shared AI platform (gateway, models, monitoring, identities, IaC plumbing).
`domain/<name>/` owns business things (agents, tools, data, prompts, apps). Domain code consumes platform
outputs; it never edits platform resources. A new domain must be addable without changing platform code.

### II. Identity first, secrets never
Every caller is an Entra identity (user, managed identity, agent identity, GitHub OIDC). Local auth and shared
keys are disabled wherever the service allows it. No secret, key, real id or tfvars file is committed. Roles are
granted at the narrowest scope that works (alias, tool server, agent), never wider for convenience.

### III. Everything as code, everything tested
Terraform is the source of truth; shell or PowerShell only where Terraform cannot reach, with the reason in a
comment. Reusable code lives in modules with validated inputs. Every module and stack has `terraform test`
cases for its security settings and input validation. `scripts/check.sh` (fmt, validate, tests, tflint, Trivy)
must pass before a change is called done. Scanner exceptions are written down with a reason and a date.

### IV. Small, reviewed, reversible changes
One feature (spec) per PR. The owner reviews every PR and runs plan/apply first. Workflows never apply on
`pull_request`; apply runs manually in a protected GitHub environment. Destroy and rebuild must work at any time.

### V. Cost-aware by design
Everything except bootstrap can be torn down and rebuilt on demand. Paid features (firewall, private networking,
premium SKUs) sit behind flags that default to off. Every resource carries `project=ailab1`, `layer`,
`managed_by=terraform`.

### VI. Fictional and synthetic only
The company is Waterdown Mutual (fictional). All data is synthetic. Nothing from any employer's systems, data,
branding or slides. Patterns may be learned from reference sites; assets and text are not copied, and code is
reused only under a compatible license.

## Verification
Facts that change (API versions, provider versions, prices, regions, quotas) are checked against current
sources when used, and anything unverified is labelled as such in the spec or PR.

## Governance
This constitution overrides other docs when they conflict. Amendments go through a PR that states the change,
the reason and the impact on existing specs, and bumps the version below.

**Version**: 1.0.0 | **Ratified**: 2026-12-23 | **Last Amended**: 2026-12-23
