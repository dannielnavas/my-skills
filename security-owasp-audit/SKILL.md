---
name: security-owasp-audit
description: >-
  Full-stack OWASP Top 10 security hardening and auditing for Angular and
  NestJS applications. Use when implementing auth, RBAC, tenant isolation,
  CORS, Helmet, rate limiting, SSRF/XSS/SQLi defenses, secret hygiene, or
  pre-release security reviews. Do NOT use for routine UI layout or BEM styling
  bugs, WCAG accessibility audits, or general Angular/NestJS refactoring
  unrelated to security.
---

# Security & OWASP Audit (Angular + NestJS)

Embed defense-in-depth security controls across **NestJS** APIs and **Angular** clients to prevent OWASP Top 10 vulnerabilities before code reaches production.

---

## Non-Negotiable Rules

1. **Zero Hardcoded Secrets**: Never commit API keys, JWT secrets, private keys, database passwords, or `.env` files. Load secrets from runtime secret managers only.
2. **Deny-by-Default Authorization**: Enforce JWT authentication and explicit role/permission checks (`@Roles(...)`) on every non-public NestJS route, and always verify resource/tenant ownership (`organizationId` / `userId`) inside use cases (prevents BOLA/IDOR).
3. **No Unsafe HTML / Eval / Raw SQL Interpolation**: Never call `bypassSecurityTrustHtml()` in Angular without strict sanitization, never use `eval()` / `new Function()`, and never interpolate user input into SQL queries (`$queryRawUnsafe` / string concatenation).
4. **Hardened HTTP Surface (NestJS)**: Enable `helmet()`, explicit CORS allowlists (never `origin: '*'` with `credentials: true`), payload size limits, and `@nestjs/throttler` rate limiting on auth and public endpoints.
5. **Safe Token Storage**: Prefer `HttpOnly`, `Secure`, `SameSite=Lax` (or `Strict`) cookies over `localStorage` for refresh/session tokens to mitigate XSS token exfiltration.
6. **Dependency & Supply-Chain Hygiene**: Run `npm audit --audit-level=high` in CI and keep lockfiles updated via Dependabot/Renovate.

---

## Security Audit Workflow

### 1. Harden NestJS Bootstrap & Auth Layer
- Apply Helmet, strict CORS, rate limiting, and `ValidationPipe` whitelisting.
- Review [nestjs-security-bootstrap.ts](./examples/nestjs-security-bootstrap.ts) and [owasp-angular-nestjs.md](./references/owasp-angular-nestjs.md).

### 2. Verify Angular Client Hygiene
- Keep Angular's built-in DOM sanitization intact; avoid `[innerHTML]` unless strictly required and sanitized.
- Enforce Content Security Policy (CSP) headers in Nginx/reverse proxy.

### 3. Run Automated Security Audit
- Scan source code for common insecure patterns and leaked secrets:
  ```bash
  ./scripts/audit-security.sh <path-to-repo>
  ```

---

## Adapting to Existing Projects

- **Inspect Before Proposing**: Inspect existing auth guards, middleware, `main.ts`, CORS/Helmet setup, reverse proxy headers, and `package.json` dependencies before recommending security changes.
- **Respect Installed Versions & Dependencies**: Build on the project's existing auth mechanism (JWT, sessions, OAuth/OIDC) and libraries rather than replacing the auth architecture out of scope.
- **Stay Within Scope**: Prioritize concrete vulnerabilities in the touched surface and document broader hardening findings separately instead of forcing unrelated refactors.
- **Report Real Verification**: Report exact commands executed (`./scripts/audit-security.sh`, `npm audit`, security tests) and real results; remember static pattern scanning does not replace security testing or manual review.

---

## Reference Index

| Topic | Reference |
| :--- | :--- |
| OWASP Top 10 controls mapped to Angular & NestJS | [references/owasp-angular-nestjs.md](./references/owasp-angular-nestjs.md) |

## Examples & Scripts

- [examples/nestjs-security-bootstrap.ts](./examples/nestjs-security-bootstrap.ts) — Hardened NestJS `main.ts` security configuration
- [scripts/audit-security.sh](./scripts/audit-security.sh) — Automated static scanner for secrets and OWASP anti-patterns

---

Verified with: TODO (no `package.json` in repo; confirm exact `helmet`, `@nestjs/throttler`, and framework versions in target project) (2026-11-27)
