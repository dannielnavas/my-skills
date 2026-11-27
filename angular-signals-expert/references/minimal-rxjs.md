# Minimal RxJS Policy & Boundary Patterns

RxJS is a powerful stream library, but using it for synchronous UI state, component communication, or simple HTTP requests adds unnecessary boilerplate, subscription leaks, and cognitive overhead. **Default to Signals; reach for RxJS only when time, concurrency, or multi-event stream composition genuinely demands it.**

---

## Replacement Matrix: Do Not Use RxJS Here

| Legacy RxJS Pattern (Avoid) | Signals-First Replacement (Use Instead) |
| :--- | :--- |
| `BehaviorSubject` for state | `signal()` inside a Native Signal Store |
| `Subject` for component events | `output()` or store method |
| `combineLatest` + `map` for derived state | `computed()` |
| `distinctUntilChanged` on state | Built-in to `signal()` / `computed()` equality |
| `ActivatedRoute.params.subscribe()` | `withComponentInputBinding()` + `input()` |
| `Observable` + `\| async` pipe in templates | Read signal directly: `users()` |
| `http.get().subscribe(...)` in component | `httpResource()` or `firstValueFrom()` in `data-access/` |
| `takeUntil(this.destroy$)` boilerplate | Signals (no subscription) or `takeUntilDestroyed()` at boundary |

---

## Justified RxJS Use Cases

RxJS **is** the right tool in these specific scenarios:

1. **Typeahead / Search with Cancellation**: `debounceTime` + `distinctUntilChanged` + `switchMap` to cancel in-flight HTTP requests when the user types rapidly.
2. **Real-Time Streams**: WebSockets (`webSocket`), Server-Sent Events (SSE), or continuous polling (`timer` + `switchMap`).
3. **Complex Concurrency & Retries**: `exhaustMap` (prevent duplicate submits), `concatMap` (ordered queues), or `retry({ count: 3, delay: ... })` with exponential backoff.
4. **Angular APIs that Return Observables**: `HttpClient` mutations, `Router.events`, `ReactiveForms` (`valueChanges`), or `BreakpointObserver`.

---

## Boundary Rules: Isolating RxJS in `data-access/`

When RxJS is justified, enforce these strict boundary rules:

1. **Zero `.subscribe()` in components**: Components should only read signals and call store methods.
2. **Convert to Signals at the boundary**: Use `toSignal()` or `rxResource()` so the rest of the app stays 100% Signals-first.
3. **Use `firstValueFrom()` for one-shot commands**: For `POST`, `PUT`, `PATCH`, and `DELETE` via `HttpClient`, convert the single emission to a `Promise` inside the API service so stores can use clean `async/await` with `try/catch/finally`.

### Pattern A: One-Shot HTTP Command (`firstValueFrom`)

```ts
// features/users/data-access/users.api.ts
import { HttpClient } from '@angular/common/http';
import { inject, Injectable } from '@angular/core';
import { firstValueFrom } from 'rxjs';
import { CreateUserDto, User } from '../models/user.model';

@Injectable({ providedIn: 'root' })
export class UsersApi {
  readonly #http = inject(HttpClient);

  getAll(): Promise<User[]> {
    return firstValueFrom(this.#http.get<User[]>('/api/users'));
  }

  create(dto: CreateUserDto): Promise<User> {
    return firstValueFrom(this.#http.post<User>('/api/users', dto));
  }

  delete(id: string): Promise<void> {
    return firstValueFrom(this.#http.delete<void>(`/api/users/${id}`));
  }
}
```

### Pattern B: Debounced Search with Automatic Cancellation (`toObservable` + `toSignal`)

Keep the RxJS pipeline encapsulated inside the store or a small helper; expose only a `Signal` to the component:

```ts
import { inject, Injectable, signal } from '@angular/core';
import { toObservable, toSignal } from '@angular/core/rxjs-interop';
import { debounceTime, distinctUntilChanged, of, switchMap, catchError } from 'rxjs';
import { HttpClient } from '@angular/common/http';

@Injectable()
export class UserSearchStore {
  readonly #http = inject(HttpClient);

  readonly query = signal('');

  readonly results = toSignal(
    toObservable(this.query).pipe(
      debounceTime(300),
      distinctUntilChanged(),
      switchMap((term) =>
        term.trim()
          ? this.#http.get<User[]>('/api/users', { params: { q: term } }).pipe(
              catchError(() => of([]))
            )
          : of([])
      )
    ),
    { initialValue: [] as User[] }
  );
}
```

### Pattern C: External Event Stream (`toSignal`)

```ts
import { inject } from '@angular/core';
import { toSignal } from '@angular/core/rxjs-interop';
import { BreakpointObserver } from '@angular/cdk/layout';
import { map } from 'rxjs';

readonly isMobile = toSignal(
  inject(BreakpointObserver)
    .observe('(max-width: 768px)')
    .pipe(map((state) => state.matches)),
  { initialValue: false }
);
```

### Pattern D: Mandatory Cleanup When Subscribing Is Unavoidable

If an imperative side-effect stream truly requires `.subscribe()` (e.g., listening to `Router.events` in `core/`), **always** pair it with `takeUntilDestroyed()` from `@angular/core/rxjs-interop`:

```ts
import { takeUntilDestroyed } from '@angular/core/rxjs-interop';

// Inside injection context (field initializer or constructor)
this.#router.events
  .pipe(
    filter((e): e is NavigationEnd => e instanceof NavigationEnd),
    takeUntilDestroyed()
  )
  .subscribe((event) => this.#analytics.trackPage(event.urlAfterRedirects));
```

---

## Decision Flowchart

Before writing RxJS, ask:
1. Is this synchronous or derived state? → Use `signal()` / `computed()` / `linkedSignal()`.
2. Is this a reactive GET tied to signal parameters? → Use `httpResource()` / `resource()`.
3. Is this a one-shot HTTP mutation? → Use `firstValueFrom()` in `data-access/`.
4. Does it need debounce, cancellation, WebSockets, or retry backoff? → Use RxJS in `data-access/` and convert to a Signal via `toSignal()` or `rxResource()`.
