# Plantilla de Feature por Slices Verticales

Copia esta plantilla al iniciar una feature nueva o un cambio de alcance medio/grande. Úsala como documento vivo durante la implementación y complétala con el resumen final antes de abrir el Pull Request.

> **Nota de adaptación**: Antes de rellenar arquitectura o comandos, inspecciona el repositorio destino (`package.json`, `angular.json`, `nest-cli.json`, `vitest.config.*`, carpetas reales) y respeta las versiones, dependencias y convenciones ya instaladas.

---

## 1. Objetivo, Alcance y Fuera de Alcance

- **Feature / Ticket**: `<ID o nombre corto>`
- **Objetivo**: `<Qué problema de usuario o negocio resuelve y cómo se medirá el éxito>`
- **Contexto técnico detectado**: `<Stack real del repo: versión de Angular/NestJS, ORM, runner de tests, gestor de paquetes>`
- **Alcance (In Scope)**:
  - `<Capacidad 1>`
  - `<Capacidad 2>`
- **Fuera de alcance (Non-Goals)**:
  - `<Qué NO se implementa en esta iteración para evitar scope creep>`
  - `<Cambios de arquitectura o herramientas que NO se tocarán>`

---

## 2. Criterios de Aceptación y Casos Límite

### Criterios de aceptación (Given / When / Then)
- **AC-1**: Dado `<precondición>`, cuando `<acción del usuario o sistema>`, entonces `<resultado observable>`.
- **AC-2**: Dado `<condición de error o dato inválido>`, cuando `<acción>`, entonces `<respuesta esperada en API y UI>`.
- **AC-3**: Dado `<usuario sin permisos>`, cuando `<intenta ejecutar la acción>`, entonces `<bloqueo en backend y comportamiento en UI>`.

### Casos límite (Edge Cases)
- [ ] Doble envío / idempotencia en acciones de escritura.
- [ ] Datos vacíos, nulos, textos muy largos o límites de paginación.
- [ ] Concurrencia o estado obsoleto (`409 Conflict` / reintento).
- [ ] Error de red o timeout recuperable sin perder el estado del formulario.
- [ ] Aislamiento por tenant/usuario (prevención de acceso a recursos ajenos).

---

## 3. Contrato API y Errores

> Si la feature es solo de frontend y reutiliza un endpoint existente, documenta aquí el contrato real consumido sin inventar campos.

### Endpoint: `<MÉTODO> /api/v1/<recurso>`
- **Autenticación / Roles**: `<JWT / sesión + roles o permisos requeridos>`
- **Parámetros (path / query)**: `<id, page, limit, filtros>`
- **Request Body**:
  ```json
  {
    "campo": "valor"
  }
  ```
- **Response exitosa (`200 OK` / `201 Created`)**:
  ```json
  {
    "id": "uuid",
    "campo": "valor",
    "createdAt": "2026-11-27T12:00:00.000Z"
  }
  ```
- **Errores esperados (RFC 9457 / formato real del proyecto)**:
  | Código | Condición | Comportamiento esperado en UI |
  | :--- | :--- | :--- |
  | `400` | Validación de DTO / payload inválido | Mostrar errores por campo con `aria-invalid` y `aria-describedby` |
  | `401` | Sesión expirada / no autenticado | Redirigir a login o renovar sesión |
  | `403` | Sin permisos o recurso de otro tenant | Mostrar estado de acceso denegado sin filtrar detalles internos |
  | `404` | Recurso inexistente | Mostrar estado no encontrado con acción de regreso |
  | `409` | Conflicto de estado o regla de negocio | Mostrar banner `role="alert"` con el `detail` seguro |

---

## 4. Estados de UI, Permisos y Accesibilidad

### Estados de UI obligatorios
- **Loading**: `<Skeleton, spinner o botón deshabilitado con aria-busy="true">`
- **Empty**: `<Mensaje claro y acción principal cuando no hay datos>`
- **Error**: `<Mensaje accionable con opción de reintento; distinguir error recuperable vs. fatal>`
- **Success**: `<Feedback inmediato, actualización del Signal Store / estado y anuncio role="status">`

### Permisos
- **Backend (fuente de verdad)**: `<Guards, decorators de roles y validación de ownership en el caso de uso>`
- **Frontend (UX)**: `<Visibilidad de botones/rutas según rol, sin asumir seguridad solo en cliente>`

### Accesibilidad (WCAG 2.1 AA)
- [ ] HTML semántico (`<button>`, `<a>`, `<label for>`, `<dialog>`).
- [ ] Operable 100% por teclado (`Tab`, `Enter`, `Space`, `Escape`) con `:focus-visible`.
- [ ] Mensajes dinámicos anunciados con `role="status"` / `role="alert"`.
- [ ] Imágenes/iconos con `alt` o `aria-hidden="true"`, y contraste >= 4.5:1.

---

## 5. Implementación por Slice Vertical

Divide la feature en slices pequeños e independientes (idealmente 150–400 líneas por PR). Aplica **solo** las skills necesarias en cada slice (ver [Guía de selección de skills](../docs/skill-selection-and-validation.md)).

### Slice 1: `<Nombre del slice — ej. Lectura / Consulta end-to-end>`
- **Skills seleccionadas**: `<ej. nestjs-clean-architecture, angular-signals-expert>`
- **Backend / Datos**: `<Migración aditiva, endpoint GET, DTOs, caso de uso>`
- **Frontend**: `<Signal Store (lectura), componente smart/dumb, estados loading/empty/error>`
- **Pruebas del slice**: `<Unit tests en Vitest del caso de uso y del store>`
- **Validación rápida**: `<Comandos concretos ejecutados al cerrar el slice>`

### Slice 2: `<Nombre del slice — ej. Mutación / Escritura>`
- **Skills seleccionadas**: `<ej. nestjs-clean-architecture, api-contract-design, angular-signals-expert, ui-accessibility-expert>`
- **Backend / Datos**: `<Endpoint POST/PATCH, validación, transacción, manejo de 409>`
- **Frontend**: `<Formulario/diálogo accesible, mutación en store, rollback/error>`
- **Pruebas del slice**: `<Unit/integration en Vitest>`
- **Validación rápida**: `<Comandos concretos ejecutados al cerrar el slice>`

### Slice 3: `<Nombre del slice — ej. Flujo E2E y cierre>`
- **Skills seleccionadas**: `<ej. testing-vitest-e2e, security-owasp-audit, git-pr-craftsman>`
- **Alcance**: `<Flujo crítico en Playwright/Cypress, verificación de permisos y revisión pre-PR>`
- **Validación de integración**: `<Build, suite completa, auditoría de seguridad y diff>`

---

## 6. Pruebas y Comandos de Validación

> Ejecuta solo comandos reales del proyecto y reporta sus resultados literales. Los scripts de auditoría buscan patrones concretos y **no sustituyen** compilación, pruebas ni revisión humana.

### Nivel 1 — Validación rápida por slice
- Auditoría estática de la(s) capa(s) tocada(s):
  - `./nestjs-clean-architecture/scripts/audit-nestjs-rules.sh <ruta-src-backend>`
  - `./angular-signals-expert/scripts/audit-angular-rules.sh <ruta-src-frontend>`
  - `./ui-accessibility-expert/scripts/audit-a11y.sh <ruta-src-frontend>`
  - `./testing-vitest-e2e/scripts/audit-test-quality.sh <ruta-tests>`
- Pruebas enfocadas del slice:
  - `<comando real de Vitest filtrado al archivo/módulo modificado>`

### Nivel 2 — Validación de integración (antes de abrir o mergear PR)
- Compilación y typecheck:
  - `<comando real de build / typecheck del proyecto>`
- Suite completa de pruebas:
  - `<comando real de suite Vitest completa>`
  - `<comando real de Playwright o Cypress E2E>`
- Seguridad y revisión del diff:
  - `./security-owasp-audit/scripts/audit-security.sh <ruta-repo>`
  - `./git-pr-craftsman/scripts/audit-pr-readiness.sh main`
  - Revisión manual de `git diff` contra los criterios de aceptación.

---

## 7. Resumen Final (Completar al Terminar)

### Archivos modificados / creados
- `<ruta/archivo-1>`: `<breve motivo del cambio>`
- `<ruta/archivo-2>`: `<breve motivo del cambio>`

### Decisiones técnicas tomadas
- `<Decisión 1 y por qué se eligió frente a la alternativa>`
- `<Adaptaciones realizadas para respetar convenciones existentes del proyecto>`

### Validaciones ejecutadas y resultados reales
| Comando ejecutado | Resultado | Notas |
| :--- | :--- | :--- |
| `<comando exacto>` | `PASS` / `FAIL` / `NO EJECUTADO` | `<resumen real: ej. 14 tests passed, 0 violations>` |

### Pendientes o seguimiento (Follow-ups)
- `<Elemento fuera de alcance o deuda controlada con ticket si aplica, o "Ninguno">`
