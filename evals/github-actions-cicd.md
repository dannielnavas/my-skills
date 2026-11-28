# Evals: `github-actions-cicd`

## Debe activarse (Positive)

1. **Prompt**: "Crea un workflow `.github/workflows/ci.yml` con permisos mínimos, `concurrency`, `timeout-minutes`, Vitest en paralelo y `npm audit`."
   - **Resultado esperado**: Activa `github-actions-cicd` y genera un YAML endurecido validable con `audit-workflows.sh`.
2. **Prompt**: "Audit our GitHub Actions workflows for script injection risks and replace `npm install` with deterministic installs."
   - **Resultado esperado**: Activa `github-actions-cicd` y corrige expresiones inseguras `${{ github.event... }}` usando `env:` y `npm ci`.

## NO debe activarse (Negative)

3. **Prompt**: "Reduce el tamaño de nuestra imagen Docker de NestJS usando multi-stage build y usuario non-root."
   - **Resultado esperado**: NO activa `github-actions-cicd`; debe activar `docker-infra-expert`.
4. **Prompt**: "Corrige un bug de validación de formulario en el componente Angular de login."
   - **Resultado esperado**: NO activa `github-actions-cicd`; debe activar `angular-signals-expert`.
