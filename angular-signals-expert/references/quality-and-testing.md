# Quality, Testing, Performance & Accessibility Guide

---

## Strict TypeScript & Angular Compiler Settings

Always enforce strict typing in `tsconfig.json`:

```json
{
  "compilerOptions": {
    "strict": true,
    "noImplicitOverride": true,
    "noPropertyAccessFromIndexSignature": true,
    "noImplicitReturns": true,
    "noFallthroughCasesInSwitch": true
  },
  "angularCompilerOptions": {
    "strictInjectionParameters": true,
    "strictInputAccessModifiers": true,
    "strictTemplates": true
  }
}
```

- Avoid `any`; use `unknown` and narrow types explicitly.
- Prefer `readonly` on properties, signals, and DTO interfaces.

---

## Testing Signals-First Code

Signals drastically simplify unit testing — no marble diagrams or `Subject` orchestration required.

### 1. Testing Native Signal Stores
Test stores as plain services by mocking only the HTTP API boundary (`data-access/*.api.ts`):

```ts
import { TestBed } from '@angular/core/testing';
import { UsersStore } from './users.store';
import { UsersApi } from './users.api';

describe('UsersStore', () => {
  let store: UsersStore;
  let apiMock: { getAll: jasmine.Spy };

  beforeEach(() => {
    apiMock = { getAll: jasmine.createSpy('getAll') };

    TestBed.configureTestingModule({
      providers: [UsersStore, { provide: UsersApi, useValue: apiMock }],
    });

    store = TestBed.inject(UsersStore);
  });

  it('loads users and derives active count', async () => {
    apiMock.getAll.and.resolveTo([
      { id: '1', name: 'Ada', active: true },
      { id: '2', name: 'Alan', active: false },
    ]);

    await store.load();

    expect(store.loading()).toBeFalse();
    expect(store.users().length).toBe(2);
    expect(store.activeCount()).toBe(1);
  });

  it('captures error state when loading fails', async () => {
    apiMock.getAll.and.rejectWith(new Error('Network error'));

    await store.load();

    expect(store.loading()).toBeFalse();
    expect(store.error()).toBeTruthy();
  });
});
```

### 2. Testing Dumb Components with Signal Inputs & Outputs
Use `fixture.componentRef.setInput()` to set `input()` / `input.required()` values and `await fixture.whenStable()` (or `fixture.detectChanges()`) in Zoneless tests:

```ts
import { TestBed } from '@angular/core/testing';
import { UserCardComponent } from './user-card.component';

describe('UserCardComponent', () => {
  it('renders user info and emits select event', async () => {
    const fixture = TestBed.createComponent(UserCardComponent);
    const selectedIds: string[] = [];

    fixture.componentRef.setInput('user', {
      id: 'u-1',
      name: 'Ada Lovelace',
      role: 'Admin',
      active: true,
    });
    fixture.componentInstance.selected.subscribe((id) => selectedIds.push(id));

    await fixture.whenStable();

    const el: HTMLElement = fixture.nativeElement;
    expect(el.querySelector('.user-card__name')?.textContent).toContain('Ada Lovelace');

    el.querySelector<HTMLButtonElement>('.user-card__action')?.click();
    expect(selectedIds).toEqual(['u-1']);
  });
});
```

> When testing components that use `effect()`, call `TestBed.flushEffects()` or `await fixture.whenStable()` to flush scheduled effects deterministically.

---

## Performance Checklist

- **Zoneless + `OnPush`**: Eliminates Zone.js monkey-patching and limits change detection to components whose read signals actually changed.
- **Defer Heavy Views**: Use `@defer (on viewport)` with `@placeholder` and `@loading` for charts, modals, and below-the-fold sections.
- **Stable `@for` Tracking**: Always use a unique identifier (`track item.id`) to prevent DOM recreation.
- **Images**: Use `NgOptimizedImage` (`ngSrc`, `width`, `height`, `priority` on LCP hero images).
- **Route-Level Code Splitting**: Lazy-load every feature via `loadChildren` / `loadComponent`.
- **Avoid Heavy Work in Templates**: Move any filtering, sorting, or formatting into `computed()` signals or pure pipes.

---

## Accessibility (a11y) Checklist

- Use semantic HTML (`<button>` for actions, `<a>` for navigation, `<main>`, `<nav>`, `<article>`). Never bind `(click)` to a `<div>` without keyboard and ARIA support.
- Always provide meaningful `alt` attributes on images (or `alt=""` for purely decorative images).
- Ensure visible keyboard focus indicators (`:focus-visible`) on every interactive BEM element.
- Announce async status and error banners using `role="status"` / `aria-live="polite"` or `role="alert"`.
- Associate every `<input>` with a `<label [for]="id">` or `aria-label`.
