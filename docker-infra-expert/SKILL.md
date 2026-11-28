---
name: docker-infra-expert
description: >-
  Expert guide for containerizing and operating Angular and NestJS apps with
  multi-stage Dockerfiles, non-root users, hardened Nginx SPA serving,
  reproducible docker-compose stacks, healthchecks, and twelve-factor config.
  Use when writing or auditing Dockerfiles, compose files, or Nginx configs. Do
  NOT use for GitHub Actions YAML workflows (use github-actions-cicd) or
  application feature code, UI bugs, and API contracts.
---

# Docker & Production Infrastructure Expert

Package **NestJS** and **Angular** applications into minimal, immutable, non-root containers with reproducible local stacks, proper healthchecks, and safe runtime configuration.

---

## Non-Negotiable Rules

1. **Multi-Stage Builds Always**: Never ship devDependencies, TypeScript source files, build caches, or Angular CLI into final runtime images.
2. **Non-Root Runtime User**: Every final container stage must run as an unprivileged `USER` (e.g., `USER node` or `nginxinc/nginx-unprivileged`). Never run production apps as `root`.
3. **Pinned Base Images**: Never use `:latest` tags in `Dockerfile` or `docker-compose.yml`. Pin explicit major/minor versions (e.g., `node:22.14-alpine`, `postgres:17-alpine`).
4. **Healthchecks & Graceful Shutdown**: Define `HEALTHCHECK` (and `/health/live`, `/health/ready` in NestJS) and handle `SIGTERM` cleanly (`app.enableShutdownHooks()`). Never wrap Node in `npm start` inside `CMD`—invoke `node dist/main.js` directly so signals propagate.
5. **Strict `.dockerignore` & Zero Baked Secrets**: Exclude `node_modules`, `.git`, `.env*`, and `dist` via `.dockerignore`. Never copy `.env` files or pass secrets via `ENV`/`ARG` in Dockerfiles.
6. **Nginx SPA Hardening for Angular**: Serve built static files with `try_files $uri $uri/ /index.html;`, immutable cache headers for hashed assets, `no-cache` for `index.html`, and security headers.

---

## Infrastructure Workflow

### 1. Containerize NestJS (Multi-Stage)
- Stage 1 (`deps` / `build`): `npm ci`, compile TypeScript, prune devDependencies.
- Stage 2 (`runtime`): Minimal `node:22-alpine`, `USER node`, `CMD ["node", "dist/main.js"]`.
- Review [Dockerfile.nestjs](./examples/Dockerfile.nestjs).

### 2. Containerize Angular (Nginx Unprivileged)
- Stage 1 (`build`): Build production Angular bundle.
- Stage 2 (`runtime`): `nginxinc/nginx-unprivileged` with custom SPA config and security headers.
- Review [Dockerfile.angular](./examples/Dockerfile.angular) and [nginx.spa.conf](./examples/nginx.spa.conf).

### 3. Build Reproducible Local Stack
- Provide `docker-compose.yml` with PostgreSQL, Redis (if needed), named volumes, and `depends_on` with `condition: service_healthy`.
- Review [docker-compose.yml](./examples/docker-compose.yml) and [containers-and-production.md](./references/containers-and-production.md).

### 4. Audit Docker & Infra Files
- Run the automated infrastructure audit script:
  ```bash
  ./scripts/audit-docker-infra.sh <path-to-repo>
  ```

---

## Adapting to Existing Projects

- **Inspect Before Proposing**: Inspect existing `Dockerfile*`, `.dockerignore`, `docker-compose*.yml`, `nginx*.conf`, `package.json` build outputs, and health endpoints before changing container setups.
- **Respect Installed Versions & Dependencies**: Align base image Node/DB versions with `package.json` engines and existing infrastructure manifests; do not introduce new orchestrators or services outside scope.
- **Stay Within Scope**: Harden or fix only the container/infra files relevant to the task without rewriting working deployment topology unnecessarily.
- **Report Real Verification**: Report exact commands run (`./scripts/audit-docker-infra.sh`, `docker build`, `docker compose config`) and real outputs; never claim a container builds or runs if it was not tested.

---

## Reference Index

| Topic | Reference |
| :--- | :--- |
| Multi-stage builds, healthchecks, logging, secrets & zero-downtime | [references/containers-and-production.md](./references/containers-and-production.md) |

## Examples & Scripts

- [examples/Dockerfile.nestjs](./examples/Dockerfile.nestjs) — Production multi-stage NestJS Dockerfile (non-root)
- [examples/Dockerfile.angular](./examples/Dockerfile.angular) — Production Angular Dockerfile with unprivileged Nginx
- [examples/nginx.spa.conf](./examples/nginx.spa.conf) — Hardened Nginx SPA config with cache & security headers
- [examples/docker-compose.yml](./examples/docker-compose.yml) — Local full-stack development compose file with healthchecks
- [scripts/audit-docker-infra.sh](./scripts/audit-docker-infra.sh) — Automated audit for Dockerfiles and compose files

---

Verified with: `node:22.14-alpine`, `nginxinc/nginx-unprivileged:1.27-alpine`, `postgres:17-alpine`, `redis:7.4-alpine` in examples (TODO: confirm runtime Docker Engine/Compose build) (2026-11-27)
