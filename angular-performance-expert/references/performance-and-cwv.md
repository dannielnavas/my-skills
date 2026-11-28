# Angular Performance & Core Web Vitals Guide

## Core Web Vitals Targets

| Metric | Target | Primary Angular Levers |
| :--- | :--- | :--- |
| **LCP** (Largest Contentful Paint) | `< 2.5s` | SSR + `provideClientHydration()`, `NgOptimizedImage` with `priority` on hero image, lazy routes, smaller initial JS bundle |
| **INP** (Interaction to Next Paint) | `< 200ms` | `ChangeDetectionStrategy.OnPush`, Zoneless/Signals, `computed()` instead of template functions, avoid synchronous long tasks on click/input |
| **CLS** (Cumulative Layout Shift) | `< 0.1` | Explicit `width`/`height` on `ngSrc` images, sized `@placeholder` blocks for `@defer`, reserve space for async banners/skeletons |

---

## Bundle Size & Budgets (`angular.json`)

Configure strict production budgets so regressions fail CI early:

```json
"budgets": [
  { "type": "initial", "maximumWarning": "350kB", "maximumError": "500kB" },
  { "type": "anyComponentStyle", "maximumWarning": "4kB", "maximumError": "8kB" }
]
```

- Ban non-tree-shakeable full imports (`import _ from 'lodash'`, `import moment from 'moment'`). Prefer native `Intl`, `date-fns`, or targeted subpath imports.
- Audit chunks with `ng build --configuration=production --stats-json`.

---

## `@defer`, Lazy Routes & Incremental Hydration

- Use `loadChildren` / `loadComponent` for every non-root route.
- Use `@defer (on viewport)` for heavy below-the-fold widgets (charts, tables, editors) with a fixed-height `@placeholder` to keep CLS at `0`.
- When SSR is enabled:
  ```ts
  provideClientHydration(withEventReplay(), withIncrementalHydration())
  ```
  Combine with `@defer (hydrate on viewport)` or `@defer (hydrate on interaction)` to cut hydration work on initial load.
- Guard browser-only DOM APIs (`window`, `localStorage`, `ResizeObserver`) inside `afterNextRender()` so SSR never crashes or triggers hydration mismatches.

---

## `NgOptimizedImage`

```html
<!-- LCP Hero Image -->
<img ngSrc="/assets/hero.webp" width="1200" height="600" priority alt="Dashboard overview" />

<!-- Below-the-fold image (lazy loaded by default) -->
<img ngSrc="/assets/report.webp" width="640" height="360" alt="Monthly analytics report" />
```

Always provide `NgOptimizedImage` in the component `imports` array and avoid setting `priority` on more than one above-the-fold LCP image.
