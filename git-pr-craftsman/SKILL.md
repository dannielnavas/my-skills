---
name: git-pr-craftsman
description: >-
  Enforce clean Git history, Conventional Commits, small focused pull requests,
  self-review checklists, and risk-based code reviews. Use when preparing
  commits, opening or reviewing pull requests, or structuring branches across
  Angular, NestJS, and infra repos. Do NOT use for writing new feature specs
  from scratch (use spec-driven-feature) or implementing framework-specific
  code, tests, or Dockerfiles.
---

# Git & Pull Request Craftsman

Keep Git history readable, bisect-friendly, and release-ready while making every pull request fast and safe to review.

---

## Non-Negotiable Rules

1. **Conventional Commits**: Every commit message follows `<type>(<scope>): <imperative summary>` (`feat`, `fix`, `refactor`, `test`, `docs`, `ci`, `chore`, `perf`, `build`).
2. **One Logical Change Per PR**: Keep PRs focused on a single vertical slice or bug fix (target **< 400 lines changed**, excluding lockfiles and generated code). Never mix unrelated formatting rewrites with functional changes.
3. **Self-Review Before Opening**: Read your entire `git diff`, remove debug artifacts (`console.log`, `.only`, commented-out blocks), and verify lint, tests, and audit scripts pass before requesting review.
4. **Risk-Based PR Description**: Every PR explains **Why**, **What changed**, **How it was verified**, and **Migration / Rollback notes** (especially for DB/infra changes).
5. **Never Force-Push Shared Branches**: Never rewrite history on `main` or shared release branches. Use `--force-with-lease` only on personal feature branches.
6. **Constructive Code Reviews**: Separate blocking issues (`[blocker]`) from non-blocking suggestions (`[nit]`), focusing on correctness, security, contracts, and maintainability—not personal style preferences.

---

## Workflow

### 1. Branch & Commit Hygiene
- Branch naming: `feat/<ticket>-<short-slug>`, `fix/<ticket>-<short-slug>`, `chore/<short-slug>`.
- Keep commits atomic and meaningful. Read [conventional-commits.md](./references/conventional-commits.md).

### 2. Run Pre-PR Automated Check
- Before pushing or opening a PR, run:
  ```bash
  ./scripts/audit-pr-readiness.sh main
  ```
- Inspect changed file count, diff size, debug leftovers, and commit format.

### 3. Write a Clear PR Description
- Use [pull-request-template.md](./examples/pull-request-template.md).

### 4. Perform Risk-Based Code Review
- Review API contracts, DB migrations, auth/tenant checks, tests, and error paths first.
- Follow [code-review-checklist.md](./references/code-review-checklist.md).

---

## Adapting to Existing Projects

- **Inspect Before Proposing**: Check `.github/pull_request_template.md`, commitlint/husky configs, and recent `git log` messages to match the repository's actual branch and commit conventions.
- **Respect Installed Versions & Dependencies**: Reuse existing Git hooks and linters; do not add commit tooling or CI checks outside the task scope.
- **Stay Within Scope**: Keep commits and PRs strictly tied to the requested change; flag unrelated findings as follow-ups rather than bundling them into the diff.
- **Report Real Verification**: Report the exact git/audit commands executed (`./scripts/audit-pr-readiness.sh`, build, tests) and their true results; never mark PR checklist items as verified if they were not run.

---

## Reference Index

| Topic | Reference |
| :--- | :--- |
| Conventional Commits & branch strategy | [references/conventional-commits.md](./references/conventional-commits.md) |
| Risk-based code review checklist | [references/code-review-checklist.md](./references/code-review-checklist.md) |

## Examples & Scripts

- [examples/pull-request-template.md](./examples/pull-request-template.md) — Ready-to-use GitHub PR template
- [scripts/audit-pr-readiness.sh](./scripts/audit-pr-readiness.sh) — Automated pre-PR diff and commit checker

---

Verified with: TODO (confirm local `git` version and repository hook/commitlint setup in target project) (2026-11-27)
