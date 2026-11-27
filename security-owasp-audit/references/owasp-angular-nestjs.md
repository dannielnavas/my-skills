# OWASP Top 10 Mapped to Angular + NestJS

Complete coverage of all 10 OWASP Top 10 categories mapped to concrete controls in **NestJS** and **Angular**:

| OWASP Risk | NestJS Defense | Angular Defense |
| :--- | :--- | :--- |
| **A01: Broken Access Control** | Global `JwtAuthGuard` + `@Roles()` + tenant ownership check in every use case | Route guards (`canMatch`) for UX only—never trust frontend guards for security |
| **A02: Cryptographic Failures** | Argon2/bcrypt for passwords, HTTPS/HSTS, `HttpOnly; Secure` cookies | Never store refresh tokens or PII in `localStorage` |
| **A03: Injection (SQLi / XSS)** | Parameterized ORM queries, `ValidationPipe({ whitelist: true, forbidNonWhitelisted: true })` | Never bypass Angular `DomSanitizer`; avoid `[innerHTML]` with untrusted data |
| **A04: Insecure Design** | Enforce business invariants server-side (recompute prices/totals from DB, never trust client totals), idempotency keys, and abuse/rate limits on sensitive flows | Treat all UI validations and disabled buttons as UX hints only; handle `409`/`429` cleanly |
| **A05: Security Misconfiguration** | `helmet()`, strict CORS allowlist, disable Swagger in production, hide stack traces | Strong CSP, `X-Frame-Options: DENY`, `X-Content-Type-Options: nosniff` in Nginx |
| **A06: Vulnerable Components** | `npm audit --audit-level=high` + container image scan (Trivy) in CI | Same `npm audit --audit-level=high` gate in frontend CI job |
| **A07: Auth Failures** | `@nestjs/throttler` on `/login`, short-lived access tokens, refresh token rotation | Auto-logout on revoked refresh token; clear client state on logout |
| **A08: Software & Data Integrity Failures** | Frozen lockfiles (`npm ci`), verify webhook HMAC signatures before processing payloads, pin CI Actions & Docker base images, never deserialize untrusted code | Load scripts/fonts from trusted origins with Subresource Integrity (SRI) when external; never dynamically execute remote code |
| **A09: Logging & Monitoring** | Structured JSON logs with `requestId`; redact `authorization`, `password`, `cookie` | Never log tokens or PII to browser console |
| **A10: Server-Side Request Forgery (SSRF)** | Validate and allowlist outbound hostnames/schemes (`https:`), block loopback/private/cloud metadata IPs (`127.0.0.1`, `10.0.0.0/8`, `169.254.169.254`), and disable blind redirects on server-side fetches | Never pass raw internal backend URLs from client inputs to proxy endpoints |
