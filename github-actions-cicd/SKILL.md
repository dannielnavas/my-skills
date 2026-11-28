---
name: github-actions-cicd
description: >-
  Expert guide for designing fast, secure GitHub Actions CI/CD pipelines for
  Angular, NestJS, Vitest, Playwright/Cypress, and Docker deployments. Use when
  creating or auditing .github/workflows files, caching, permissions, npm audit
  gates, or release automation. Do NOT use for Dockerfile/Nginx container setup
  (use docker-infra-expert) or application feature implementation, UI bugs, and
  API contract design.
---

# GitHub Actions CI/CD Expert

Build deterministic, secure, and fast **GitHub Actions** pipelines that enforce quality gates (lint, Vitest, skill audits, build, E2E) on every pull request and deploy safely to staging and production.

---

## Non-Negotiable Rules

1. **Least-Privilege `permissions`**: Explicitly declare `permissions: { contents: read }` at workflow top level and grant elevated scopes only on the specific job that needs them. Never leave default write-all tokens.
2. **Concurrency Cancellation**: Always configure `concurrency` with `cancel-in-progress: true` on PR workflows to stop wasting runner minutes on superseded commits (never cancel in-progress production deploys).
3. **Explicit `timeout-minutes`**: Set `timeout-minutes` on every job (e.g., `10`–`20`) so hung tests or network calls never burn 6 hours of runner quota.
4. **No Script Injection from Untrusted Contexts**: Never interpolate `${{ github.event.pull_request.title }}`, branch names, or issue bodies directly inside `run:` shell commands—pass them via `env:` variables.
5. **Deterministic Installs & Caching**: Always use frozen lockfile installs (`npm ci` / `pnpm install --frozen-lockfile`) with dependency caching (`actions/setup-node` cache). Never use `npm install` in CI.
6. **Separated Fast Gates, Dependency Audit & Heavy E2E**: Run lint, typecheck, Vitest, dependency vulnerability checks (`npm audit --audit-level=high` or package-manager equivalent), and audit scripts in parallel on every PR; isolate Playwright/Cypress and Docker build/push jobs with artifact uploads on failure.

---

## Workflow Design Steps

### 1. Structure PR Quality Gates (`ci.yml`)
- Run `lint`, `typecheck`, `vitest`, `build`, and skill audit scripts in parallel jobs.
- Read [workflow-security-and-speed.md](./references/workflow-security-and-speed.md).
- Review [ci-fullstack.yml](./examples/ci-fullstack.yml).

### 2. Configure E2E in CI (`e2e.yml`)
- Run Playwright/Cypress against built artifacts or preview services; upload HTML reports, traces, or screenshots only `if: failure()`.
- Review [e2e-playwright.yml](./examples/e2e-playwright.yml).

### 3. Harden Supply Chain & Environments
- Pin third-party actions to full commit SHAs (with version comments) or trusted major tags.
- Protect `production` deployments with GitHub Environments, required reviewers, and OIDC federation instead of static cloud keys.

### 4. Audit Workflow Files
- Run the automated GitHub Actions audit script:
  ```bash
  ./scripts/audit-workflows.sh .github/workflows
  ```

---

## Adapting to Existing Projects

- **Inspect Before Proposing**: Read existing `.github/workflows/*.yml`, `package.json` scripts, lockfiles (`package-lock.json`, `pnpm-lock.yaml`, `yarn.lock`), and Node version files (`.nvmrc`) before editing pipelines.
- **Respect Installed Versions & Dependencies**: Match the repository's real package manager, Node version, workspace layout, and deployment targets—do not invent scripts or switch package managers.
- **Stay Within Scope**: Avoid reorganizing unrelated workflows or altering release triggers unless requested; keep changes minimal and auditable.
- **Report Real Verification**: Report the exact checks executed (e.g., `./scripts/audit-workflows.sh`, YAML validation) and note that workflow runtime behavior is only fully verified once triggered on GitHub Actions.

---

## Reference Index

| Topic | Reference |
| :--- | :--- |
| Workflow security, caching, OIDC, matrix & environments | [references/workflow-security-and-speed.md](./references/workflow-security-and-speed.md) |

## Examples & Scripts

- [examples/ci-fullstack.yml](./examples/ci-fullstack.yml) — Parallel PR workflow for Angular + NestJS + Vitest
- [examples/e2e-playwright.yml](./examples/e2e-playwright.yml) — Playwright E2E workflow with trace uploads on failure
- [scripts/audit-workflows.sh](./scripts/audit-workflows.sh) — Automated linter for `.github/workflows/*.yml`

---

Verified with: `actions/checkout@v4`, `actions/setup-node@v4`, `actions/upload-artifact@v4`, Node 22 in examples (TODO: confirm live GitHub Actions runner execution) (2026-11-27)
