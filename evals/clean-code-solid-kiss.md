# Evals: `clean-code-solid-kiss`

## Debe activarse (Positive)

1. **Prompt**: "Refactoriza este `PricingService` de 600 líneas con un `switch` gigante aplicando SRP, OCP y KISS sin sobre-ingeniería."
   - **Resultado esperado**: Activa `clean-code-solid-kiss` y propone descomposición con mapa de estrategias tipado y guard clauses.
2. **Prompt**: "Review this TypeScript domain module for God classes, `any` escape hatches, deep nesting, and premature abstractions."
   - **Resultado esperado**: Activa `clean-code-solid-kiss` y evalúa complejidad, regla de tres (DRY), YAGNI y `audit-clean-code.sh`.

## NO debe activarse (Negative)

3. **Prompt**: "Convierte este componente Angular de `@Input()` y `*ngFor` a Signals `input()` y `@for`."
   - **Resultado esperado**: NO activa `clean-code-solid-kiss`; debe activar `angular-signals-expert`.
4. **Prompt**: "Escribe pruebas unitarias en Vitest para `CreateOrderUseCase` mockeando el puerto de repositorio."
   - **Resultado esperado**: NO activa `clean-code-solid-kiss`; debe activar `testing-vitest-e2e`.
