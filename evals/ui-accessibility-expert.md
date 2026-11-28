# Evals: `ui-accessibility-expert`

## Debe activarse (Positive)

1. **Prompt**: "Haz accesible según WCAG 2.1 AA nuestro diálogo de confirmación en Angular: foco, cierre con `Escape`, `aria-labelledby` y `role="alert"`."
   - **Resultado esperado**: Activa `ui-accessibility-expert` y propone `<dialog>`, gestión de foco, atributos ARIA y `audit-a11y.sh`.
2. **Prompt**: "Audit our Angular HTML templates and SCSS to fix clickable `<div>` elements, missing `alt` attributes, and `outline: none`."
   - **Resultado esperado**: Activa `ui-accessibility-expert` y corrige semántica HTML y `:focus-visible`.

## NO debe activarse (Negative)

3. **Prompt**: "Migra este servicio Angular basado en `BehaviorSubject` a un Signal Store nativo con `computed()`."
   - **Resultado esperado**: NO activa `ui-accessibility-expert`; debe activar `angular-signals-expert`.
4. **Prompt**: "Diseña la estrategia de pruebas E2E en Playwright y la pirámide de testing con Vitest."
   - **Resultado esperado**: NO activa `ui-accessibility-expert`; debe activar `testing-vitest-e2e`.
