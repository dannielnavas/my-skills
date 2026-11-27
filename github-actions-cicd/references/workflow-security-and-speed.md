# GitHub Actions Security & Performance Guide

## Security Checklist

1. **Least-Privilege `GITHUB_TOKEN`**:
   ```yaml
   permissions:
     contents: read
   ```
   Grant `packages: write`, `id-token: write`, or `pull-requests: write` only inside the single job that requires it.

2. **Prevent Shell Injection**:
   ```yaml
   # BAD: attacker can craft a PR title with $(...)
   run: echo "${{ github.event.pull_request.title }}"

   # GOOD: pass through env var
   env:
     PR_TITLE: ${{ github.event.pull_request.title }}
   run: printf '%s\n' "$PR_TITLE"
   ```

3. **Prefer OIDC Over Long-Lived Secrets**: Use `id-token: write` to authenticate with AWS, GCP, or Azure instead of storing static access keys in repository secrets.

4. **Never Use `pull_request_target` with Untrusted Checkout**: Avoid checking out fork PR code under `pull_request_target`, as it runs with write tokens and access to secrets.

5. **Dependency Vulnerability Gate (`npm audit`)**: Run a dedicated parallel job on every PR/push to `main` to block `high` and `critical` CVEs before merge:
   ```yaml
   - run: npm audit --audit-level=high
   ```
   - Use `--omit=dev` only if your policy scopes gating strictly to production runtime dependencies; otherwise audit the full dependency tree.
   - Adapt the command to the repository's package manager (`pnpm audit --audit-level=high` or `yarn npm audit --severity high`).

---

## Speed & Cost Optimization

- **Dependency Caching**: Use `actions/setup-node@v4` with `cache: 'pnpm'` (or `'npm'`).
- **Path Filtering**: In monorepos, skip backend jobs when only `apps/web/**` changed (or use Turborepo/Nx affected commands).
- **Concurrency Groups**:
  ```yaml
  concurrency:
    group: ${{ github.workflow }}-${{ github.ref }}
    cancel-in-progress: ${{ github.ref != 'refs/heads/main' }}
  ```
- **Fail Fast on Lint/Typecheck**: Keep fast static checks parallel with Vitest so developers get feedback in < 2 minutes.
