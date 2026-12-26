# ai-platform-labs

Infrastructure, GitHub workflows and domain apps for AI Labs (rameshagowda.github.io/ailabs/), as code.
Fictional company (Waterdown Mutual), synthetic data only. No real keys or secrets in this repo.

- `platform/` shared AI platform: bootstrap (state + GitHub OIDC), foundation, foundry, ai-gateway
- `domain/waterdown/` the insurance use case: tools (MCP/REST), agents, apps
- `.github/workflows/` platform-up, platform-down, domain-deploy
- `modules/` reusable Terraform modules (tested with `terraform test`)
- `.specify/memory/constitution.md` principles (GitHub Spec Kit)
- `specs/NNN-name/` one feature per rebuild step: spec, plan, tasks
- `docs/rebuild-plan.md` roadmap index (one line per step, links to specs); `docs/current-state.md` as-built reference
- `docs/engineering-standards.md` how code is built, checked and released
- `CLAUDE.md` / `AGENTS.md` rules coding agents follow in this repo

Run all quality gates locally: `scripts/check.sh` (fmt, validate, unit tests, tflint, Trivy)

All Azure resources are tagged `project=ailab1`.
