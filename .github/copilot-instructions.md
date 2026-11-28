# GitHub Copilot Instructions — My Skills Repository

This repository (`my-skills`) is a collection of reusable **Agent Skills** for a full-stack TypeScript workflow (**Angular 19/20+ Signals**, **NestJS**, **Vitest**, **Playwright/Cypress**, **GitHub Actions**, and **Docker/Infra**). See [AGENTS.md](../AGENTS.md) for the canonical repository guide.

## Repository Conventions

1. **Skill Structure**: Every skill lives in a top-level `kebab-case/` directory containing:
   - `SKILL.md` with valid YAML frontmatter (`name` matching folder name, concise `description` in English explaining when to activate and when NOT to use it).
   - `references/` for deep technical guides loaded on demand.
   - `examples/` for minimal, production-quality code or config examples.
   - `scripts/` for executable Bash audit scripts (`set -euo pipefail`, exit `0` on pass, `1` on violations, `2` on invalid usage).
2. **Keep `SKILL.md` Concise**: Put non-negotiable rules and workflow steps in `SKILL.md` (< 120 lines); offload detailed reference tables and code snippets to `references/` and `examples/`. Never add relative links outside the skill folder (`../`) inside `SKILL.md`.
3. **Verify Every Change**:
   - Ensure all `.sh` scripts have executable permissions (`chmod +x`) and pass `bash -n` (and `shellcheck` when available).
   - Verify every skill's audit script passes with 0 violations against its own `examples/` directory and run `tests/run-audit-tests.sh` when present.
   - Update `README.md`, `docs/skill-selection-and-validation.md`, and plugin/installer manifests whenever a skill is added, renamed, or removed.
4. **Language Convention**:
   - Skill internals (`SKILL.md`, `references/`, `examples/`, `scripts/`) are written in clear technical English for maximum cross-agent compatibility.
   - Repository user-facing documentation (`README.md`, `AGENTS.md`, `docs/`, `templates/feature-vertical-slice-template.md`) is maintained in Spanish.
