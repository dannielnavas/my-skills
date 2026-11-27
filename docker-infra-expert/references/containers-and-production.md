# Containers & Production Operations Guide

## Essential `.dockerignore`

Always place a `.dockerignore` next to your `Dockerfile`:

```text
node_modules
dist
.git
.github
.env
.env.*
*.log
coverage
playwright-report
```

---

## Health Probes (Liveness vs. Readiness)

- **`GET /api/health/live`**: Returns `200 OK` if the Node.js event loop is responsive (do NOT query the database here, or a brief DB hiccup will trigger restart loops).
- **`GET /api/health/ready`**: Verifies PostgreSQL/Redis connectivity; load balancers stop routing traffic when readiness fails.

---

## Twelve-Factor Runtime Configuration

- Build **once**, deploy the same immutable image to staging and production.
- Inject environment variables at runtime via orchestrator secrets (Kubernetes Secrets, AWS Secrets Manager, Vault, Cloud Run env)—never bake environment-specific `.env` files into images.
- Emit structured JSON logs to `stdout`/`stderr` (e.g., `nestjs-pino`) so log aggregators parse them without file rotation inside containers.

---

## Resource Limits & Security Context

- Always set CPU and memory limits/requests in Kubernetes, ECS, or Compose.
- Run with `readOnlyRootFilesystem: true` where possible, mounting `/tmp` as `tmpfs`.
- Scan built images in CI with Trivy or Grype before pushing to production registries.
