# Evals: `docker-infra-expert`

## Debe activarse (Positive)

1. **Prompt**: "Crea un `Dockerfile` multi-stage non-root para nuestra API NestJS y un `docker-compose.yml` local con PostgreSQL y healthchecks."
   - **Resultado esperado**: Activa `docker-infra-expert` y genera imágenes pineadas sin `:latest`, `USER node`, `HEALTHCHECK` y `node dist/main.js`.
2. **Prompt**: "Harden our Angular Nginx container config with SPA fallback, immutable asset caching, and security headers."
   - **Resultado esperado**: Activa `docker-infra-expert` y entrega `nginxinc/nginx-unprivileged` con `try_files` y `Cache-Control`.

## NO debe activarse (Negative)

3. **Prompt**: "Agrega caché de npm y un job de `npm audit --audit-level=high` en `.github/workflows/ci.yml`."
   - **Resultado esperado**: NO activa `docker-infra-expert`; debe activar `github-actions-cicd`.
4. **Prompt**: "Crea el endpoint `POST /api/v1/invoices` en NestJS con validación de DTO y transacción."
   - **Resultado esperado**: NO activa `docker-infra-expert`; debe activar `nestjs-clean-architecture`.
