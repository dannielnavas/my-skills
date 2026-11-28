# Evals: `angular-signals-expert`

## Debe activarse (Positive)

1. **Prompt**: "Migra `UsersService` de `BehaviorSubject` y `@Input()`/`*ngIf` a un Signal Store nativo con `input()` y `@for` en Angular."
   - **Resultado esperado**: Activa `angular-signals-expert` y propone Signal Store con `#state`, `computed()`, `OnPush` y control flow moderno.
2. **Prompt**: "Create a standalone Angular smart/dumb component pair for the orders list with strict BEM SCSS styling."
   - **Resultado esperado**: Activa `angular-signals-expert` y separa `feature/` (smart) y `ui/` (dumb) con SCSS BEM sin `::ng-deep` ni `!important`.

## NO debe activarse (Negative)

3. **Prompt**: "Audita los roles ARIA, foco de teclado y contraste WCAG 2.1 AA de nuestro modal de confirmación en Angular."
   - **Resultado esperado**: NO activa `angular-signals-expert`; debe activar `ui-accessibility-expert`.
4. **Prompt**: "Elimina los `page.waitForTimeout()` y corrige los tests flaky de Playwright para el flujo de checkout."
   - **Resultado esperado**: NO activa `angular-signals-expert`; debe activar `testing-vitest-e2e`.
