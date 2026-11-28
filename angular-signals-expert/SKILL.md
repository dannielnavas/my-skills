---
name: angular-signals-expert
description: >-
  Expert guide for building and refactoring modern Angular frontend applications
  using a Signals-first paradigm, minimal RxJS, native Signal Stores,
  feature-first architecture, and strict BEM SCSS. Use when creating Angular
  features, components, or stores, migrating RxJS to Signals, or auditing
  Angular code. Do NOT use for WCAG ARIA/keyboard audits (use
  ui-accessibility-expert), E2E/Vitest strategy (use testing-vitest-e2e), or
  NestJS backend, Docker, and CI/CD tasks.
---

# Angular Signals Expert

Use this skill to architect, implement, refactor, and audit modern Angular (19/20+) applications with **Signals everywhere**, **RxJS strictly minimized**, **native Signal Stores**, **Standalone + Zoneless architecture**, and **strict BEM SCSS**.

---

## Non-Negotiable Rules

1. **Standalone & Zoneless-Ready**: Never create `NgModule`s. Every component, directive, and pipe must be standalone with `ChangeDetectionStrategy.OnPush`. Prefer `provideZonelessChangeDetection()`.
2. **Signals First**: Use `signal()`, `computed()`, and `linkedSignal()` for all reactive state. Use signal-based component APIs: `input()`, `input.required()`, `output()`, `model()`, `viewChild()`, `viewChildren()`, `contentChild()`, `contentChildren()`.
3. **Native Signal Stores**: Manage feature state in injectable services using private writable signals (`#state = signal(...)`), public `.asReadonly()` / `computed()` selectors, and explicit mutation methods. Do not use `BehaviorSubject` for state.
4. **Minimal RxJS Boundary**: Keep RxJS strictly in `data-access/` and only for complex async streams (e.g., `debounceTime` + `switchMap`, WebSockets, retry backoff). Convert streams at the boundary via `httpResource()`, `rxResource()`, `toSignal()`, or `firstValueFrom()`. Never call `.subscribe()` in components.
5. **Modern Angular Syntax**: Use `inject()` instead of constructor DI. Use built-in control flow (`@if`, `@for` with `track`, `@switch`, `@defer`) — never `*ngIf`, `*ngFor`, or `*ngSwitch`.
6. **Strict BEM in SCSS**: Name classes `.block`, `&__element`, `&--modifier`. Never exceed 1 nesting level for BEM children, never create double elements (`.a__b__c`), never use `::ng-deep`, `!important`, ID selectors, or bare HTML tag selectors.

---

## Implementation Workflow

Follow these steps whenever creating or refactoring Angular code:

### 1. Place Code in the Right Architectural Layer
- Put app-wide singletons, functional guards/interceptors, and global config in `core/`.
- Put domain-agnostic reusable UI components, pipes, and utilities in `shared/`.
- Put business capabilities in `features/<domain>/` split into `data-access/`, `feature/` (smart), `ui/` (dumb), `models/`, and `<domain>.routes.ts`.
- Read [architecture.md](./references/architecture.md) when scaffolding projects, routes, or enforcing layer boundaries.

### 2. Design State Before UI (Signals-First)
- Model the minimal source-of-truth state as private `signal()`s inside a native Signal Store (`features/<domain>/data-access/`).
- Derive every computed view value with `computed()` and every dependent resettable value with `linkedSignal()`.
- Use `httpResource()` or `resource()` for reactive read queries; use `async/await` + `firstValueFrom()` for imperative mutations (POST/PUT/PATCH/DELETE).
- Read [signals-first.md](./references/signals-first.md) and review [feature-store.ts](./examples/feature-store.ts).

### 3. Enforce the Minimal RxJS Boundary
- Before importing any RxJS operator, verify whether `signal()`, `computed()`, `httpResource()`, or `firstValueFrom()` solves the problem cleanly.
- If RxJS is genuinely required, isolate it in `data-access/` and expose only Signals to components.
- Read [minimal-rxjs.md](./references/minimal-rxjs.md) for the exact replacement matrix and boundary patterns.

### 4. Build Smart and Dumb Components
- **Smart (`feature/`)**: Inject Signal Stores, coordinate route params and user actions, pass data down via signals, handle events. See [smart-component.ts](./examples/smart-component.ts).
- **Dumb (`ui/`)**: Pure presentational components using only `input()`, `output()`, and `model()` — never inject stores or HTTP services. See [dumb-component.ts](./examples/dumb-component.ts).

### 5. Style with Strict BEM SCSS
- Scope each component to a single semantic BEM block matching its role.
- Use `:host` for host layout (`display: block;`), CSS custom properties for tokens, and `[class.block--modifier]="signal()"` in templates.
- Read [bem-styles.md](./references/bem-styles.md) and review [dumb-component.scss](./examples/dumb-component.scss).

### 6. Test and Audit
- Write focused unit tests for Signal Stores and components using `setInput()` and direct signal assertions. Read [quality-and-testing.md](./references/quality-and-testing.md).
- Run the automated anti-pattern audit script against the target Angular source directory:
  ```bash
  ./scripts/audit-angular-rules.sh <path-to-src>
  ```
  See [audit-angular-rules.sh](./scripts/audit-angular-rules.sh).
- Verify the project builds cleanly (`ng build`) and tests pass (`ng test`) with zero TypeScript strict errors.

---

## Adapting to Existing Projects

- **Inspect Before Proposing**: Read `package.json`, `angular.json`, `tsconfig.json`, and existing folder/style conventions before scaffolding new directories or changing patterns.
- **Respect Installed Versions & Dependencies**: Use only Angular APIs supported by the installed `@angular/core` version (e.g., verify availability of `linkedSignal`, `httpResource`, or Zoneless APIs) and avoid adding new packages without justification.
- **Stay Within Scope**: Do not rewrite unrelated `NgModule`s, RxJS services, or CSS architecture outside the task; apply modern rules incrementally to touched files.
- **Report Real Verification**: List the exact commands executed (`ng build`, tests, `./scripts/audit-angular-rules.sh`) and their actual outcomes—never claim checks passed if they were not run, and remember the audit script checks static patterns only.

---

## Reference Index (Load On Demand)

| Topic | Reference |
| :--- | :--- |
| Folder structure, Standalone, Zoneless, DI, Routing | [references/architecture.md](./references/architecture.md) |
| Signals, `computed`, `linkedSignal`, `httpResource`, Native Signal Stores, `effect` | [references/signals-first.md](./references/signals-first.md) |
| RxJS replacement table, justified RxJS cases, boundary bridges | [references/minimal-rxjs.md](./references/minimal-rxjs.md) |
| Strict BEM naming, SCSS nesting, `:host`, CSS custom properties | [references/bem-styles.md](./references/bem-styles.md) |
| Strict mode, testing Signals, performance, accessibility | [references/quality-and-testing.md](./references/quality-and-testing.md) |

## Code Examples

- [examples/feature-store.ts](./examples/feature-store.ts) — Native Signal Store with async loading, error state, and `computed()` selectors
- [examples/smart-component.ts](./examples/smart-component.ts) — Smart container component with `OnPush`, `inject()`, and `@if`/`@for`
- [examples/dumb-component.ts](./examples/dumb-component.ts) — Pure presentational component with `input()`, `output()`, `model()`
- [examples/dumb-component.scss](./examples/dumb-component.scss) — Strict BEM SCSS with `:host` and CSS design tokens

---

Verified with: TODO (no `package.json` in repo; confirm exact `@angular/core` version in target project) (2026-11-27)
