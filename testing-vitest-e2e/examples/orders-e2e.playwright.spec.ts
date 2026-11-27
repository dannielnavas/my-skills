// Reference Example: Anti-Flaky Playwright E2E Spec
import { expect, test } from '@playwright/test';

test.describe('Order cancellation flow', () => {
  test('cancels a pending order and updates status badge', async ({ page }) => {
    await page.route('**/api/v1/orders/ord-123/cancel', async (route) => {
      await route.fulfill({
        status: 200,
        contentType: 'application/json',
        body: JSON.stringify({
          id: 'ord-123',
          status: 'CANCELLED',
          cancellationReason: 'Customer changed mind',
          cancelledAt: '2026-11-27T12:00:00.000Z',
        }),
      });
    });

    await page.goto('/orders/ord-123');

    await page.getByRole('button', { name: 'Cancel order' }).click();
    await page.getByLabel('Cancellation reason').fill('Customer changed mind');
    await page.getByRole('button', { name: 'Confirm cancellation' }).click();

    await expect(page.getByRole('status')).toContainText('Order cancelled');
    await expect(page.getByTestId('order-status-badge')).toHaveText('CANCELLED');
  });

  test('displays server error when order is already shipped (409)', async ({ page }) => {
    await page.route('**/api/v1/orders/ord-456/cancel', async (route) => {
      await route.fulfill({
        status: 409,
        contentType: 'application/problem+json',
        body: JSON.stringify({
          title: 'Conflict',
          status: 409,
          detail: 'Order ord-456 has already shipped.',
        }),
      });
    });

    await page.goto('/orders/ord-456');

    await page.getByRole('button', { name: 'Cancel order' }).click();
    await page.getByLabel('Cancellation reason').fill('Too late');
    await page.getByRole('button', { name: 'Confirm cancellation' }).click();

    await expect(page.getByRole('alert')).toContainText('already shipped');
  });
});
