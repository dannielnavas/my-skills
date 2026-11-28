# Evals: `testing-vitest-e2e`

## Debe activarse (Positive)

1. **Prompt**: "Escribe tests unitarios en Vitest para `OrdersStore` (Angular) y `CancelOrderUseCase` (NestJS), más un E2E en Playwright sin sleeps."
   - **Resultado esperado**: Activa `testing-vitest-e2e` y usa AAA, `vi.fn()`, selectores accesibles (`getByRole`) y aserciones web-first.
2. **Prompt**: "Audit our Cypress and Vitest test suites to eliminate `.only`, numeric `cy.wait(3000)`, and brittle XPath selectors."
   - **Resultado esperado**: Activa `testing-vitest-e2e` y ejecuta `audit-test-quality.sh` reemplazando esperas arbitrarias por alias de red.

## NO debe activarse (Negative)

3. **Prompt**: "Refactoriza `UsersComponent` de Angular para reemplazar `*ngIf` por `@if` y añadir `OnPush`."
   - **Resultado esperado**: NO activa `testing-vitest-e2e`; debe activar `angular-signals-expert`.
4. **Prompt**: "Configura `docker-compose.yml` con PostgreSQL y Redis para desarrollo local."
   - **Resultado esperado**: NO activa `testing-vitest-e2e`; debe activar `docker-infra-expert`.
