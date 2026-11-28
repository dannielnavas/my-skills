---
name: angular-performance-expert
description: >-
  Expert guide for optimizing Angular runtime and loading performance: bundle
  budgets, @defer blocks, lazy routes, SSR and incremental hydration,
  NgOptimizedImage, Core Web Vitals (LCP, INP, CLS), and eliminating expensive
  template patterns. Use when reducing bundle size, fixing slow renders or CWV
  regressions, or auditing Angular performance. Do NOT use for general Signals
  or BEM migration (use angular-signals-expert), WCAG ARIA audits (use
  ui-accessibility-expert), or NestJS/Docker tasks.
---

# Angular Performance Expert

Optimize **Angular** loading speed, runtime responsiveness, and **Core Web Vitals (LCP, INP, CLS)** through strict bundle budgets, lazy boundaries, `@defer`, SSR/hydration, and `NgOptimizedImage`.

---

## Non-Negotiable Rules

1. **Lazy Routes Always**: Every feature route must use `loadComponent` or `loadChildren`—never eagerly import heavy feature components in top-level route tables.
2. **Defer Below-the-Fold & Heavy UI**: Wrap charts, rich editors, modals, and below-the-fold widgets in `@defer (on viewport)` / `@defer (on interaction)` with `@placeholder` to avoid layout shifts (CLS).
3. **Images via `NgOptimizedImage`**: Use `ngSrc` with explicit `width`/`height` (or `fill`) on content images and add `priority` to the single LCP hero image. Never leave raw `<img src="...">` without dimensions on above-the-fold media.
4. **SSR & Hydration Discipline**: Enable `provideClientHydration(withEventReplay())` when SSR is active, guard browser-only APIs (`window`, `document`) with `afterNextRender()`, and prefer incremental hydration (`@defer (hydrate on viewport)`) for heavy blocks.
5. **No Expensive Template Patterns**: Never invoke heavy computations, array `.filter()`/`.sort()`, or new object allocations directly in templates—derive values with `computed()` or pure pipes, and enforce `ChangeDetectionStrategy.OnPush`.
6. **Bundle Hygiene & Budgets**: Enforce `angular.json` budgets (`initial` warning/error), ban full-library barrel imports (`lodash`, `moment`), and inspect bundles with source-map-explorer / esbuild metafile before adding dependencies.

---

## Optimization Workflow

1. **Measure First**: Profile LCP, INP, CLS, and initial JS bundle (`ng build --stats-json` or Lighthouse/DevTools) before optimizing.
2. **Cut Initial JS**: Convert eager feature routes to `loadChildren`/`loadComponent`, replace heavy libraries, and isolate non-critical UI with `@defer`. Read [performance-and-cwv.md](./references/performance-and-cwv.md) and [lazy-routes-and-defer.ts](./examples/lazy-routes-and-defer.ts).
3. **Eliminate Runtime & CLS Bottlenecks**: Replace raw `<img>` with `NgOptimizedImage`, move template calculations to `computed()`, and verify SSR hydration stability.
4. **Audit Statically**:
   ```bash
   ./scripts/audit-angular-performance.sh <path-to-src>
   ```

---

## Adapting to Existing Projects

- **Inspect Before Proposing**: Check `angular.json` (`budgets`, `ssr`), `package.json`, and existing routing/image setup before recommending SSR, incremental hydration, or `@defer` syntax.
- **Respect Installed Versions & Dependencies**: Verify the installed `@angular/core` version supports `@defer (hydrate ...)`, `withEventReplay()`, or `NgOptimizedImage` before using them.
- **Stay Within Scope**: Optimize only the routes, components, or bundles in scope without rewriting unrelated features.
- **Report Real Verification**: Report exact commands run (`ng build`, bundle sizes, `./scripts/audit-angular-performance.sh`) and real outputs—static checks do not replace profiling or Lighthouse measurements.

---

## Reference Index

| Topic | Reference |
| :--- | :--- |
| Bundle budgets, `@defer`, SSR hydration, `NgOptimizedImage` & CWV | [references/performance-and-cwv.md](./references/performance-and-cwv.md) |

## Examples & Scripts

- [examples/lazy-routes-and-defer.ts](./examples/lazy-routes-and-defer.ts) — Lazy routing, `@defer`, `NgOptimizedImage`, and `computed()` selectors
- [scripts/audit-angular-performance.sh](./scripts/audit-angular-performance.sh) — Static performance anti-pattern audit script

---

Verified with: TODO (no `package.json` in repo; confirm exact `@angular/core`, `@angular/ssr`, and `angular.json` builder versions in target project) (2026-11-27)
