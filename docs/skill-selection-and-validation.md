# Guía de Selección de Skills y Niveles de Validación

En un flujo de desarrollo real **no debes activar todas las skills en cada tarea**. Seleccionar solo las skills relevantes reduce ruido, evita sobre-ingeniería y mantiene los cambios enfocados en el alcance real del ticket.

---

## 1. Guía de Selección de Skills por Tipo de Cambio

Usa esta matriz para elegir el conjunto mínimo de skills según el tipo de tarea:

| Tipo de cambio | Skills recomendadas | Skills opcionales (solo si aplica) | Skills a omitir |
| :--- | :--- | :--- | :--- |
| **Feature full stack** | `spec-driven-feature` → `nestjs-clean-architecture`, `angular-signals-expert`, `testing-vitest-e2e` | `api-contract-design` (si crea/altera contratos públicos), `ui-accessibility-expert` (si añade formularios/modales), `git-pr-craftsman` (al cerrar PR) | `docker-infra-expert`, `github-actions-cicd` (salvo que cambie infra/CI) |
| **Cambio de contrato API** | `api-contract-design`, `nestjs-clean-architecture` | `testing-vitest-e2e` (tests de contrato/integración), `angular-signals-expert` (si se actualiza el consumidor Angular en el mismo PR) | `docker-infra-expert`, `github-actions-cicd`, `ui-accessibility-expert` |
| **Bug solo de UI** | `angular-signals-expert` | `ui-accessibility-expert` (si afecta foco, teclado, contraste o ARIA), `testing-vitest-e2e` (test de regresión del bug) | `spec-driven-feature`, `nestjs-clean-architecture`, `api-contract-design`, `docker-infra-expert`, `github-actions-cicd`, `security-owasp-audit` |
| **Refactor Angular** | `angular-signals-expert`, `clean-code-solid-kiss`, `testing-vitest-e2e` | `angular-performance-expert` (si el objetivo es bundle/CWV/SSR), `ui-accessibility-expert` (si se reescriben plantillas interactivas), `git-pr-craftsman` (para mantener PRs revisables) | `nestjs-clean-architecture`, `api-contract-design`, `docker-infra-expert`, `github-actions-cicd`, `spec-driven-feature` |
| **Optimización de rendimiento Angular** | `angular-performance-expert`, `testing-vitest-e2e` | `angular-signals-expert` (si implica migrar a `OnPush`/`computed()`), `git-pr-craftsman` | `nestjs-clean-architecture`, `api-contract-design`, `docker-infra-expert`, `github-actions-cicd`, `spec-driven-feature` |
| **Cambio de autenticación o permisos** | `security-owasp-audit`, `nestjs-clean-architecture`, `testing-vitest-e2e` | `angular-signals-expert` (si cambian guards/estado de sesión en cliente), `api-contract-design` (si cambian códigos `401`/`403` o headers) | `docker-infra-expert`, `github-actions-cicd`, `ui-accessibility-expert` |
| **Ajuste de CI/CD o Docker** | `github-actions-cicd` y/o `docker-infra-expert` | `security-owasp-audit` (si involucra secretos, OIDC o hardening de imagen), `git-pr-craftsman` | `angular-signals-expert`, `nestjs-clean-architecture`, `api-contract-design`, `ui-accessibility-expert`, `spec-driven-feature` |

### Ejemplos concretos de aplicación

1. **Feature full stack (ej. cancelación de órdenes)**:
   - Inicia con `spec-driven-feature` usando [templates/feature-vertical-slice-template.md](../templates/feature-vertical-slice-template.md).
   - Slice backend: `nestjs-clean-architecture` + `api-contract-design`.
   - Slice frontend: `angular-signals-expert` + `ui-accessibility-expert` (porque incluye modal de confirmación).
   - Cierre: `testing-vitest-e2e` + `git-pr-craftsman`.
2. **Cambio de contrato API (ej. añadir filtro y paginación a `GET /api/v1/orders`)**:
   - Usa `api-contract-design` + `nestjs-clean-architecture` y añade pruebas de regresión con `testing-vitest-e2e`. No hace falta escribir una spec extensa ni tocar infra.
3. **Bug solo de UI (ej. un botón no se deshabilita al guardar o un estilo BEM rompe en móvil)**:
   - Usa solo `angular-signals-expert` (y `testing-vitest-e2e` para cubrir el bug). Evita cargar skills de backend, specs o seguridad.
4. **Refactor Angular (ej. migrar un módulo de `BehaviorSubject` y `*ngIf` a Signals)**:
   - Usa `angular-signals-expert` + `testing-vitest-e2e` para garantizar que no cambia el comportamiento observable.
5. **Cambio de autenticación o permisos (ej. restringir un endpoint a rol `admin` y validar tenant)**:
   - Usa `security-owasp-audit` + `nestjs-clean-architecture` + `testing-vitest-e2e` (probando `401`/`403` y aislamiento de tenant).
6. **Ajuste de CI/CD o Docker (ej. optimizar caché en GitHub Actions o pasar `Dockerfile` a multi-stage non-root)**:
   - Usa únicamente `github-actions-cicd` y/o `docker-infra-expert` (más `security-owasp-audit` si cambian permisos/secretos).

---

## 2. Dos Niveles de Validación

Validar todo en cada pequeño cambio ralentiza el desarrollo; validar solo al final oculta errores hasta el último momento. Divide la verificación en **dos niveles**:

### Nivel 1: Validación rápida por slice (durante el desarrollo)

Ejecútala al terminar cada slice vertical o cambio acotado (objetivo: feedback en segundos o pocos minutos):

1. **Auditoría estática solo de la(s) capa(s) tocada(s)**:
   - Spec: `./spec-driven-feature/scripts/audit-spec.sh <ruta-spec.md>`
   - Backend NestJS: `./nestjs-clean-architecture/scripts/audit-nestjs-rules.sh <ruta-src-backend>`
   - Contratos API: `./api-contract-design/scripts/audit-api-contracts.sh <ruta-src-backend>`
   - Frontend Angular: `./angular-signals-expert/scripts/audit-angular-rules.sh <ruta-src-frontend>`
   - Performance Angular: `./angular-performance-expert/scripts/audit-angular-performance.sh <ruta-src-frontend>`
   - Accesibilidad: `./ui-accessibility-expert/scripts/audit-a11y.sh <ruta-src-frontend>`
   - Clean Code (SOLID/KISS): `./clean-code-solid-kiss/scripts/audit-clean-code.sh <ruta-src>`
   - Calidad de tests: `./testing-vitest-e2e/scripts/audit-test-quality.sh <ruta-tests>`
   - Workflows GitHub Actions: `./github-actions-cicd/scripts/audit-workflows.sh .github/workflows`
   - Docker / Infra: `./docker-infra-expert/scripts/audit-docker-infra.sh <ruta-repo>`
2. **Pruebas enfocadas**: ejecuta únicamente los specs de Vitest (o el spec E2E concreto) relacionados con los archivos modificados.

### Nivel 2: Validación de integración (antes de abrir o mergear el PR)

Ejecútala una vez que todos los slices de la rama están integrados:

1. **Compilación y tipado estricto**: build real del backend y/o frontend según los scripts definidos en `package.json` del proyecto.
2. **Pruebas completas**: suite completa de Vitest (unit + integration) y suite E2E (Playwright o Cypress) aplicable al cambio.
3. **Auditoría de seguridad**:
   ```bash
   ./security-owasp-audit/scripts/audit-security.sh <ruta-repo>
   ```
4. **Gate pre-push y reporte de comentarios (`PRE_PUSH_REVIEW.md`)**:
   ```bash
   ./pre-push-code-gate/scripts/audit-pre-push.sh --base main --report PRE_PUSH_REVIEW.md
   ./pre-push-code-gate/scripts/audit-pre-push.sh --check-report PRE_PUSH_REVIEW.md
   ```
   Si `PRE_PUSH_REVIEW.md` contiene mejoras pendientes o bloqueadores, **no se debe ejecutar `git push`** hasta corregirlas y regenerar el archivo con `Status: PASS`.
5. **Revisión del diff y preparación del PR**:
   ```bash
   ./git-pr-craftsman/scripts/audit-pr-readiness.sh main
   ```
   Seguido de una revisión manual del `git diff` verificando criterios de aceptación, casos límite, migraciones y alcance.

---

## 3. Alcance Real de los Scripts de Auditoría

> **Importante**: Los scripts `scripts/audit-*.sh` de este repositorio realizan **búsquedas estáticas de patrones concretos** (como decoradores legacy, `process.env`, `waitForTimeout`, tags `:latest` o secretos comunes). Son una red de seguridad rápida y determinista, pero:
> - **No sustituyen** la compilación ni el chequeo de tipos (`tsc`, `ng build`, `nest build`).
> - **No sustituyen** las pruebas unitarias, de integración ni E2E.
> - **No sustituyen** la revisión humana de lógica de negocio, contratos, rendimiento ni seguridad profunda.
> - **Nunca afirmes** que una compilación, prueba o auditoría pasó si el comando no se ejecutó realmente; reporta siempre los comandos ejecutados y sus resultados reales (o indica qué quedó pendiente).
