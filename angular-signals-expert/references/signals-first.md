# Signals-First State & Reactivity Guide

In modern Angular, **Signals are the default reactive primitive** for component APIs, local UI state, derived values, async data fetching, and feature stores.

---

## Core Signal Primitives

### 1. Writable State: `signal()`
Hold minimal source-of-truth state. Prefer `update()` for transitions based on previous state and `set()` for full replacement.

```ts
readonly count = signal(0);

increment(): void {
  this.count.update((c) => c + 1);
}
```

### 2. Derived State: `computed()`
**Never duplicate state or compute values in getters or `effect()`.** Any value derived from one or more signals must be a `computed()`. It is lazy, memoized, and glitch-free.

```ts
readonly items = signal<CartItem[]>([]);
readonly total = computed(() =>
  this.items().reduce((sum, item) => sum + item.price * item.qty, 0)
);
readonly isEmpty = computed(() => this.items().length === 0);
```

### 3. Dependent Resettable State: `linkedSignal()`
Use `linkedSignal()` when local writable state must automatically reset or recalculate whenever a source signal changes (e.g., resetting selected option or pagination page when a filter changes).

```ts
readonly categories = input.required<Category[]>();

// Writable, yet resets to the first category whenever `categories()` changes
readonly selectedCategory = linkedSignal(() => this.categories()[0] ?? null);
```

---

## Signal-Based Component APIs

Replace all legacy decorators (`@Input`, `@Output`, `@ViewChild`, `@ContentChild`) with signal functions:

| Legacy Decorator (Avoid) | Modern Signal API (Required) |
| :--- | :--- |
| `@Input() title = ''` | `readonly title = input('')` |
| `@Input({ required: true }) user!: User` | `readonly user = input.required<User>()` |
| `@Input() set id(v: string)` | `readonly id = input.required<string>()` + `computed()` |
| `@Output() save = new EventEmitter<User>()` | `readonly save = output<User>()` |
| `@Input() value` + `@Output() valueChange` | `readonly value = model<string>('')` |
| `@ViewChild('search') el!: ElementRef` | `readonly searchEl = viewChild<ElementRef<HTMLInputElement>>('search')` |
| `@ViewChildren(TabComponent) tabs` | `readonly tabs = viewChildren(TabComponent)` |
| `@ContentChild(HeaderDirective) header` | `readonly header = contentChild(HeaderDirective)` |

### Input Transforms
Use built-in transforms (`booleanAttribute`, `numberAttribute`) directly in `input()`:

```ts
readonly disabled = input(false, { transform: booleanAttribute });
readonly pageSize = input(20, { transform: numberAttribute });
```

---

## Reactive Async Data: `httpResource()` & `resource()`

For reactive read queries driven by signals (filters, IDs, pagination), use `httpResource()` (Angular 19.2+/20+) or `resource()`. They handle cancellation, loading states, and errors automatically without manual subscriptions.

```ts
readonly userId = input.required<string>();

readonly userResource = httpResource<User>(() => `/api/users/${this.userId()}`);

// In template:
// @if (userResource.isLoading()) { ... }
// @else if (userResource.error()) { ... }
// @else if (userResource.hasValue()) { {{ userResource.value().name }} }
```

Use `resource()` when calling an `async` function (`fetch` or `firstValueFrom`):

```ts
readonly query = signal('');

readonly results = resource({
  params: () => ({ q: this.query().trim() }),
  loader: async ({ params, abortSignal }) => {
    if (!params.q) return [];
    const res = await fetch(`/api/search?q=${encodeURIComponent(params.q)}`, {
      signal: abortSignal,
    });
    if (!res.ok) throw new Error('Search failed');
    return (await res.json()) as SearchResult[];
  },
});
```

---

## Native Signal Store Pattern

Manage feature state using a dedicated injectable service in `features/<domain>/data-access/<domain>.store.ts`.

### Rules for Native Signal Stores
1. **Encapsulate mutations**: Keep writable signals `private` (using `#` private fields or `private readonly`).
2. **Expose read-only signals**: Expose state via `.asReadonly()` and derived slices via `computed()`.
3. **Explicit intent methods**: Mutate state only through well-named public methods (`load()`, `select(id)`, `create(dto)`, `clearError()`).
4. **Normalize async status**: Track `status` (`'idle' | 'loading' | 'success' | 'error'`) and `error` (`string | null`) explicitly.
5. **No `BehaviorSubject`**: Never mix `BehaviorSubject` into a Signal Store.

```ts
@Injectable()
export class TasksStore {
  readonly #api = inject(TasksApi);

  readonly #items = signal<Task[]>([]);
  readonly #filter = signal<'all' | 'open' | 'done'>('all');
  readonly #loading = signal(false);
  readonly #error = signal<string | null>(null);

  // Public read-only state
  readonly items = this.#items.asReadonly();
  readonly filter = this.#filter.asReadonly();
  readonly loading = this.#loading.asReadonly();
  readonly error = this.#error.asReadonly();

  // Derived selectors
  readonly filteredItems = computed(() => {
    const f = this.#filter();
    const list = this.#items();
    if (f === 'open') return list.filter((t) => !t.completed);
    if (f === 'done') return list.filter((t) => t.completed);
    return list;
  });

  readonly remainingCount = computed(
    () => this.#items().filter((t) => !t.completed).length
  );

  setFilter(filter: 'all' | 'open' | 'done'): void {
    this.#filter.set(filter);
  }

  async load(): Promise<void> {
    this.#loading.set(true);
    this.#error.set(null);
    try {
      const tasks = await this.#api.getAll();
      this.#items.set(tasks);
    } catch {
      this.#error.set('Could not load tasks.');
    } finally {
      this.#loading.set(false);
    }
  }
}
```

See [examples/feature-store.ts](../examples/feature-store.ts) for a full reference implementation.

---

## Disciplined Use of `effect()`

`effect()` is an **escape hatch**, not a state management tool.

### Valid Uses of `effect()`
- Syncing signal state to browser APIs (`localStorage`, `document.title`, CSS classes on `<body>`).
- Imperative third-party DOM integrations (charts, canvas, maps, focus management).
- Logging / analytics telemetry.

### Anti-Patterns (Never Do This)
- **Never** write to another signal inside `effect()` to derive state → use `computed()`.
- **Never** reset local state inside `effect()` when an input changes → use `linkedSignal()`.
- **Never** trigger HTTP calls directly inside `effect()` when `httpResource()` or an explicit event handler works.

---

## Built-In Control Flow & Change Detection

- Always set `changeDetection: ChangeDetectionStrategy.OnPush` on every component.
- Always use `@if`, `@else`, `@for (item of items(); track item.id)`, `@empty`, `@switch`, and `@defer`.
- Never use `*ngIf`, `*ngFor`, `*ngSwitch`, or `CommonModule` just for control flow.
- Always provide a stable unique key in `track` (e.g., `track user.id`); only use `track $index` for static primitive lists.
