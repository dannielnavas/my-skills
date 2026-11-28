# Evals: `angular-performance-expert`

## Debe activarse (Positive)

1. **Prompt**: "El bundle inicial de nuestra app Angular supera 800 kB y el LCP es lento; optimiza con lazy routes, `@defer`, `NgOptimizedImage` y presupuestos."
   - **Resultado esperado**: Activa `angular-performance-expert` y propone `loadComponent`/`loadChildren`, `@defer (on viewport)`, `ngSrc` con `priority` y `budgets`.
2. **Prompt**: "Fix hydration mismatches and slow INP caused by calling `.filter()` inside Angular templates during SSR."
   - **Resultado esperado**: Activa `angular-performance-expert`, reemplaza cálculos en template por `computed()` y aplica `afterNextRender()` + `provideClientHydration(withEventReplay())`.

## NO debe activarse (Negative)

3. **Prompt**: "Crea un Signal Store nativo para gestionar el CRUD de usuarios con estilos BEM SCSS."
   - **Resultado esperado**: NO activa `angular-performance-expert`; debe activar `angular-signals-expert`.
4. **Prompt**: "Audita los roles ARIA, foco de teclado y contraste WCAG 2.1 AA de los formularios en Angular."
   - **Resultado esperado**: NO activa `angular-performance-expert`; debe activar `ui-accessibility-expert`.
