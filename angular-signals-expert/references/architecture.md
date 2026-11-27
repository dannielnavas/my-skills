# Angular Architecture Guide

A solid Angular architecture isolates business domains, enforces strict unidirectional dependencies, and leverages Standalone APIs and Zoneless change detection from day one.

---

## Feature-First Directory Structure

Organize code by **business domain**, not by technical file type at the root level:

```text
src/
├── styles/                      # Global design tokens, reset, typography, mixins
│   ├── _tokens.scss
│   ├── _reset.scss
│   └── styles.scss
└── app/
    ├── core/                    # App-wide singletons & infrastructure (loaded once)
    │   ├── auth/                # Auth store, functional guards, auth interceptor
    │   ├── config/              # Environment tokens, API base URL injection token
    │   ├── http/                # Error/logging functional interceptors
    │   └── layout/              # Shell, header, sidebar, footer components
    ├── shared/                  # Domain-agnostic reusable building blocks
    │   ├── ui/                  # Design system primitives (button, modal, badge, input)
    │   ├── pipes/               # Pure stateless pipes
    │   ├── directives/          # Reusable attribute directives
    │   └── utils/               # Pure TypeScript helper functions
    ├── features/                # Isolated business domains
    │   └── <domain>/            # e.g., users/, orders/, billing/
    │       ├── data-access/     # HTTP API services, Native Signal Stores, DTO mappers
    │       ├── feature/         # Smart (container) components bound to routes/stores
    │       ├── ui/              # Dumb (presentational) components for this domain
    │       ├── models/          # Domain interfaces, types, enums/unions
    │       └── <domain>.routes.ts
    ├── app.config.ts            # Application providers (Zoneless, Router, HttpClient)
    ├── app.routes.ts            # Top-level lazy route definitions
    └── app.component.ts         # Root shell entry
```

---

## Dependency Boundary Rules

Enforce these import rules strictly to prevent spaghetti coupling:

| Layer | Can Import From | Must NEVER Import From |
| :--- | :--- | :--- |
| `core/` | `shared/`, Angular/external libs | `features/` |
| `shared/` | `shared/` (other pure utilities/ui) | `core/`, `features/` |
| `features/<A>/ui/` | `shared/`, `features/<A>/models/` | `data-access/`, `core/` stores, other `features/<B>/` |
| `features/<A>/data-access/` | `core/` (config/http), `shared/utils/`, `features/<A>/models/` | `ui/`, `feature/`, other `features/<B>/` |
| `features/<A>/feature/` | `features/<A>/data-access/`, `features/<A>/ui/`, `features/<A>/models/`, `shared/` | Internals of other `features/<B>/` |

> **Cross-feature communication**: If two features truly need to share data, promote the shared state/contract to `core/` or expose a public `index.ts` barrel containing only the approved public API (models or a read-only facade).

---

## Application Bootstrap (`app.config.ts`)

Always bootstrap standalone with Zoneless change detection, fetch-backed `HttpClient`, functional interceptors, and router component input binding:

```ts
import { ApplicationConfig, provideZonelessChangeDetection } from '@angular/core';
import { provideRouter, withComponentInputBinding, withViewTransitions } from '@angular/router';
import { provideHttpClient, withFetch, withInterceptors } from '@angular/common/http';
import { appRoutes } from './app.routes';
import { authInterceptor } from './core/http/auth.interceptor';

export const appConfig: ApplicationConfig = {
  providers: [
    provideZonelessChangeDetection(),
    provideRouter(appRoutes, withComponentInputBinding(), withViewTransitions()),
    provideHttpClient(withFetch(), withInterceptors([authInterceptor])),
  ],
};
```

> `withComponentInputBinding()` lets route params (`:id`) and query params bind directly to signal `input()` properties on routed smart components — eliminating `ActivatedRoute.paramMap.subscribe()`.

---

## Lazy Routing & Functional Guards

Every feature must be lazy-loaded via `loadChildren` or `loadComponent`:

```ts
// app.routes.ts
import { Routes } from '@angular/router';
import { authGuard } from './core/auth/auth.guard';

export const appRoutes: Routes = [
  {
    path: 'users',
    canMatch: [authGuard],
    loadChildren: () =>
      import('./features/users/users.routes').then((m) => m.USERS_ROUTES),
  },
  { path: '', redirectTo: 'users', pathMatch: 'full' },
];
```

Use **functional guards** and **functional interceptors** with `inject()`:

```ts
// core/auth/auth.guard.ts
import { inject } from '@angular/core';
import { CanMatchFn, Router } from '@angular/router';
import { AuthStore } from './auth.store';

export const authGuard: CanMatchFn = () => {
  const auth = inject(AuthStore);
  const router = inject(Router);
  return auth.isAuthenticated() ? true : router.createUrlTree(['/login']);
};
```

---

## Smart vs. Dumb Component Separation

### Smart Components (`feature/`)
- Routed pages or top-level feature containers.
- Inject Native Signal Stores (`inject(UsersStore)`).
- Read route params via `input()` (with `withComponentInputBinding()`).
- Pass primitive/model values down to Dumb components and handle their `output()` events by calling store methods.
- Minimal template markup and styling (mostly layout composition).

### Dumb Components (`ui/`)
- Zero knowledge of stores, HTTP, or routing.
- Receive all data via `input()` / `input.required()` / `model()`.
- Emit all user intent via `output()`.
- Own their visual presentation and strict BEM SCSS.
- Easily reusable and trivially unit-testable.

---

## Dependency Injection Rules

- **Always use `inject()`** as class field initializers (never `constructor(private service: MyService)`).
- Scope stores intentionally:
  - `providedIn: 'root'` for app-wide or cached feature state (e.g., `AuthStore`, `ThemeStore`).
  - Component-level `providers: [FeatureStore]` (or route-level `providers: [FeatureStore]`) when state should be destroyed automatically upon leaving a feature route.
- Use `InjectionToken` for environment configuration (`API_BASE_URL`) instead of importing `environment.ts` directly inside services.
