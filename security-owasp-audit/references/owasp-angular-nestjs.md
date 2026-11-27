# OWASP Top 10 Mapped to Angular + NestJS

| OWASP Risk | NestJS Defense | Angular Defense |
| :--- | :--- | :--- |
| **A01: Broken Access Control** | Global `JwtAuthGuard` + `@Roles()` + tenant ownership check in every use case | Route guards (`canMatch`) for UX only—never trust frontend guards for security |
| **A02: Cryptographic Failures** | Argon2/bcrypt for passwords, HTTPS/HSTS, `HttpOnly; Secure` cookies | Never store refresh tokens or PII in `localStorage` |
| **A03: Injection (SQLi / XSS)** | Parameterized ORM queries, `ValidationPipe({ whitelist: true, forbidNonWhitelisted: true })` | Never bypass Angular `DomSanitizer`; avoid `[innerHTML]` with untrusted data |
| **A05: Security Misconfiguration** | `helmet()`, strict CORS allowlist, disable Swagger in production, hide stack traces | Strong CSP, `X-Frame-Options: DENY`, `X-Content-Type-Options: nosniff` in Nginx |
| **A06: Vulnerable Components** | `npm audit --audit-level=high` + container image scan (Trivy) in CI | Same in frontend CI job |
| **A07: Auth Failures** | `@nestjs/throttler` on `/login`, short-lived access tokens, refresh token rotation | Auto-logout on revoked refresh token; clear client state on logout |
| **A09: Logging & Monitoring** | Structured JSON logs with `requestId`; redact `authorization`, `password`, `cookie` | Never log tokens or PII to browser console |
