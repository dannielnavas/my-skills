# Conventional Commits & Branch Hygiene

## Commit Format

```text
<type>(<scope>): <short imperative summary in lowercase>

[optional body explaining WHY, not what]

[optional footer: BREAKING CHANGE: ... / Closes #123]
```

### Allowed Types

| Type | When to Use | SemVer Impact |
| :--- | :--- | :--- |
| `feat` | New user-facing or API capability | `MINOR` |
| `fix` | Bug fix in production code | `PATCH` |
| `perf` | Performance improvement | `PATCH` |
| `refactor` | Code restructuring without behavior change | None |
| `test` | Adding or improving Vitest/Playwright/Cypress tests | None |
| `ci` | GitHub Actions workflows or build scripts | None |
| `build` | Dockerfiles, dependencies, bundler config | None |
| `docs` | README, ADRs, specs, OpenAPI docs | None |
| `chore` | Maintenance tasks with no src/test impact | None |

### Good vs. Bad Examples
- Good: `feat(orders): add idempotent order cancellation endpoint`
- Good: `fix(auth): prevent token refresh loop on 401 responses`
- Good: `ci(github): cache pnpm store and run vitest in parallel`
- Bad: `update files`, `wip`, `fix bug`, `changes`
