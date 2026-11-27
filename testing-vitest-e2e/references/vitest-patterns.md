# Vitest Patterns (NestJS + Angular)

## Core Principles

- Follow **AAA (Arrange, Act, Assert)** with a clear blank line separating each phase.
- Prefer **fake/in-memory ports** or typed `vi.fn()` mocks over deep module mocking (`vi.mock()`).
- Always reset mocks (`vi.clearAllMocks()` or `restoreMocks: true` in `vitest.config.ts`) to guarantee test isolation.

---

## Testing NestJS Use Cases with Vitest

- Instantiate the use case directly with mocked repository ports—no need to boot the entire NestJS `TestingModule` for pure unit tests (runs in milliseconds).
- Reserve `Test.createTestingModule()` + `supertest` for HTTP integration tests that verify `ValidationPipe`, guards, and RFC 9457 exception filters.

---

## Testing Angular Signal Stores & Components with Vitest

- Provide `provideZonelessChangeDetection()`, `provideHttpClient()`, and `provideHttpClientTesting()` in `TestBed`.
- Assert signal values synchronously (`expect(store.filteredUsers()).toHaveLength(2)`).
- Set signal inputs via `fixture.componentRef.setInput('user', mockUser)` and trigger rendering with `await fixture.whenStable()`.

---

## Recommended `vitest.config.ts` Hygiene

```ts
export default defineConfig({
  test: {
    globals: false,
    clearMocks: true,
    restoreMocks: true,
    mockReset: true,
    coverage: {
      provider: 'v8',
      reporter: ['text', 'lcov'],
      thresholds: { statements: 80, branches: 75, functions: 80, lines: 80 },
    },
  },
});
```
