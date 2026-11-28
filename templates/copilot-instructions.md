# GitHub Copilot Custom Instructions — Full-Stack Angular + NestJS

Follow these workspace-wide engineering standards on every task. When working on a specific phase, load the matching Agent Skill from `.github/skills/` (or `~/.copilot/skills/`), or invoke it directly via `/<skill-name>`.

## Core Stack & Standards

- **Specs First**: Before implementing a non-trivial feature, define Goal, Non-Goals, Acceptance Criteria (Given/When/Then), API Contract, UI States (`loading`, `empty`, `error`, `success`), and Vertical Slices (`spec-driven-feature`).
- **Frontend (Angular 19/20+)**: Standalone + `ChangeDetectionStrategy.OnPush` + Zoneless-ready, Signals-first (`signal`, `computed`, `linkedSignal`, `input`, `output`, `model`), native Signal Stores (no `BehaviorSubject`, no `.subscribe()` in components), `inject()`, `@if`/`@for`, strict BEM SCSS (`angular-signals-expert`), and WCAG 2.1 AA accessibility (`ui-accessibility-expert`).
- **Backend (NestJS)**: Modular domain boundaries (`presentation/`, `application/`, `domain/`, `infrastructure/`), thin controllers, explicit use cases, strict `ValidationPipe({ whitelist: true, forbidNonWhitelisted: true, transform: true })`, typed config (no scattered `process.env`), RFC 9457 error responses, paginated lists, and safe transactions/migrations (`nestjs-clean-architecture`, `api-contract-design`).
- **Testing**: Vitest for unit/integration tests (AAA structure, mocked boundaries) and Playwright or Cypress for E2E with accessible role/label selectors and zero arbitrary sleeps (`testing-vitest-e2e`).
- **Security**: OWASP Top 10 hygiene—deny-by-default auth & tenant checks, Helmet, strict CORS allowlist, no hardcoded secrets, no `bypassSecurityTrust*`, no `eval` or unsafe raw SQL (`security-owasp-audit`).
- **Git, CI/CD & Infra**: Pre-push code gate with `PRE_PUSH_REVIEW.md` blocking push on unresolved findings (`pre-push-code-gate`); Conventional Commits and focused vertical PRs (`git-pr-craftsman`); least-privilege GitHub Actions with `permissions:`, `timeout-minutes:`, and `npm ci` (`github-actions-cicd`); multi-stage non-root Dockerfiles with pinned tags and `HEALTHCHECK` (`docker-infra-expert`).

## Available Agent Skills

- `/spec-driven-feature`
- `/nestjs-clean-architecture`
- `/api-contract-design`
- `/angular-signals-expert`
- `/angular-performance-expert`
- `/ui-accessibility-expert`
- `/clean-code-solid-kiss`
- `/testing-vitest-e2e`
- `/security-owasp-audit`
- `/pre-push-code-gate`
- `/git-pr-craftsman`
- `/github-actions-cicd`
- `/docker-infra-expert`
