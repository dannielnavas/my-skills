# Anti-Flaky E2E Patterns (Playwright & Cypress)

## Selector Priority Hierarchy

1. **Accessible Role + Name**: `page.getByRole('button', { name: 'Cancel order' })` / `cy.findByRole('button', { name: /cancel order/i })`
2. **Form Label / Placeholder**: `page.getByLabel('Cancellation reason')`
3. **Explicit Test ID**: `page.getByTestId('order-status-badge')` / `cy.get('[data-testid="order-status-badge"]')`
4. **Never**: BEM classes (`.order-card__btn--primary`), nth-child, or XPath.

---

## Eliminating Flakiness

| Flaky Anti-Pattern | Deterministic Replacement |
| :--- | :--- |
| `await page.waitForTimeout(2000)` | `await expect(page.getByRole('status')).toHaveText('Cancelled')` |
| `cy.wait(3000)` | `cy.intercept('POST', '/api/v1/orders/*/cancel').as('cancel'); ... cy.wait('@cancel')` |
| Sharing 1 seeded record across specs | Create/seed fresh data via API helper in `beforeEach` |
| Logging in through UI on every test | Reuse `storageState` (Playwright) or `cy.session()` (Cypress) |

---

## CI Configuration Essentials

- **Playwright**: `retries: process.env.CI ? 2 : 0`, `trace: 'on-first-retry'`, `screenshot: 'only-on-failure'`, `video: 'retain-on-failure'`.
- **Cypress**: `retries: { runMode: 2, openMode: 0 }`, `video: false` (or upload only on failure), `screenshotOnRunFailure: true`.
