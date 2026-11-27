---
name: testing-vitest-e2e
description: >-
  Expert guide for writing fast, deterministic, anti-flaky tests across Angular
  and NestJS using Vitest for unit/integration tests and Playwright or Cypress
  for E2E tests. Use this skill when designing a test strategy, writing Vitest
  specs for NestJS use cases or Angular Signal Stores, authoring Playwright or
  Cypress suites, eliminating flaky tests, or auditing test quality.
---

# Testing Strategy: Vitest + Playwright / Cypress

Build a practical testing pyramid that catches real regressions quickly without brittle, slow, or flaky test suites.

---

## Non-Negotiable Rules

1. **Test Behavior, Not Implementation**: Assert observable outputs, state transitions, HTTP contracts, and user-visible UI—never assert private methods or internal call counts unless verifying an external side effect.
2. **Vitest for Unit & Integration**: Use **Vitest** (`describe`, `it`, `expect`, `vi.fn()`, `vi.spyOn()`) with strict AAA structure (Arrange, Act, Assert) and isolated mocks reset via `beforeEach` / `vi.restoreAllMocks()`.
3. **Zero Hardcoded Sleeps**: Never use `page.waitForTimeout(...)`, `cy.wait(3000)`, or `setTimeout` to wait for UI/async state. Always wait on web-first assertions (`expect(locator).toBeVisible()`) or explicit network aliases (`cy.wait('@createOrder')`).
4. **Accessible Selectors First**: In Playwright and Cypress, locate elements by role, label, or text (`getByRole`, `getByLabel`, `findByRole`) first, falling back to `data-testid` only when no semantic selector exists. Never depend on fragile CSS/BEM classes or XPath.
5. **No `.only` or Silenced Tests in Main**: Never commit `.only`, `fit`, `fdescribe`, or unexplained `.skip` tests.
6. **Isolated Test Data**: Every test creates or seeds its own independent state. Never rely on execution order or shared mutable fixtures between tests.

---

## Testing Workflow

### 1. Choose the Right Layer
- **Unit (Vitest)**: Pure domain logic, NestJS use cases with mocked repository ports, Angular Signal Stores (`computed`, optimistic updates, rollbacks), pipes, and validators.
- **Integration (Vitest + Supertest / TestBed)**: NestJS controller + ValidationPipe + exception filter; Angular smart/dumb component interactions using `fixture.componentRef.setInput()`.
- **E2E (Playwright or Cypress)**: Critical user journeys only (auth, checkout/order creation, key error paths). Keep E2E focused and fast.

### 2. Write Deterministic Vitest Specs
- Mock at the **port/boundary** (repository interface, `HttpClient`), not internal helper functions.
- Always test at least: happy path, validation/error path, and one edge case.
- Read [vitest-patterns.md](./references/vitest-patterns.md) and review [create-order.use-case.spec.ts](./examples/create-order.use-case.spec.ts).

### 3. Write Anti-Flaky E2E Specs (Playwright / Cypress)
- Encapsulate page selectors and actions in small Page Object helpers.
- Intercept or seed deterministic backend states before asserting UI transitions.
- Read [e2e-playwright-cypress.md](./references/e2e-playwright-cypress.md) and review [orders-e2e.playwright.spec.ts](./examples/orders-e2e.playwright.spec.ts) or [orders-e2e.cypress.cy.ts](./examples/orders-e2e.cypress.cy.ts).

### 4. Audit Test Quality
- Run the automated test quality audit:
  ```bash
  ./scripts/audit-test-quality.sh <path-to-tests>
  ```

---

## Reference Index

| Topic | Reference |
| :--- | :--- |
| Vitest patterns for NestJS use cases & Angular Signals | [references/vitest-patterns.md](./references/vitest-patterns.md) |
| Anti-flaky Playwright & Cypress patterns | [references/e2e-playwright-cypress.md](./references/e2e-playwright-cypress.md) |

## Examples & Scripts

- [examples/create-order.use-case.spec.ts](./examples/create-order.use-case.spec.ts) — Vitest unit test for a NestJS use case
- [examples/orders-e2e.playwright.spec.ts](./examples/orders-e2e.playwright.spec.ts) — Playwright E2E spec with role selectors and web-first assertions
- [examples/orders-e2e.cypress.cy.ts](./examples/orders-e2e.cypress.cy.ts) — Cypress E2E spec with network intercept aliases
- [scripts/audit-test-quality.sh](./scripts/audit-test-quality.sh) — Automated anti-pattern checker for Vitest/Playwright/Cypress files
