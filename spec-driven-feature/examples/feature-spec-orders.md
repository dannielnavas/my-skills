# Feature Spec: Order Cancellation

- **Owner**: Platform Team
- **Status**: Approved
- **Target Stack**: Angular (Signals) + NestJS + PostgreSQL

## 1. Goal & Context
- **Problem**: Operators currently must contact engineering to cancel pending orders.
- **Success Metric**: Operators can cancel eligible orders in < 10 seconds with full audit trail.

## 2. Non-Goals (Out of Scope)
- Partial line-item cancellations.
- Automated payment refunds (handled asynchronously by billing worker).

## 3. Acceptance Criteria
- **AC-1**: Given an order with status `PENDING`, when an `operator` cancels it with a reason (min 5 chars), then status becomes `CANCELLED`, `cancelledAt` is set, and the UI reflects the new status immediately.
- **AC-2**: Given an order with status `SHIPPED` or `DELIVERED`, when cancellation is attempted, then the API returns `409 Conflict` and the UI displays an actionable error banner.
- **AC-3**: Given an already `CANCELLED` order, when cancellation is retried, then the API responds idempotently (`200 OK`) without duplicating audit records.

## 4. API Contract
### `POST /api/v1/orders/:id/cancel`
- **Auth / Roles**: `Bearer JWT`, roles: `['admin', 'operator']`
- **Request Body**:
  ```json
  { "reason": "Customer requested cancellation before dispatch" }
  ```
- **Success Response (`200 OK`)**:
  ```json
  {
    "id": "ord_01HZX...",
    "status": "CANCELLED",
    "cancellationReason": "Customer requested cancellation before dispatch",
    "cancelledAt": "2026-11-27T12:00:00.000Z"
  }
  ```
- **Error Responses**: `400` (reason < 5 chars), `403` (missing role), `404` (order not found), `409` (order already shipped/delivered).

## 5. Data Model & Migrations
- Additive migration on `orders`: add nullable `cancellation_reason VARCHAR(500)` and `cancelled_at TIMESTAMPTZ`.
- Index on `(status, cancelled_at)` for reporting queries.

## 6. UI States & Interaction (Angular)
- **Loading**: Disable confirm button and show inline spinner during `OrdersStore.cancelOrder()`.
- **Empty**: N/A (action lives on order detail view; cancel button hidden for non-`PENDING` orders).
- **Error**: Keep modal open, display server `detail` message, allow retry or close.
- **Success**: Close modal, update order in `OrdersStore`, show confirmation toast.

## 7. Edge Cases & Security
- Verify tenant ownership (`order.organizationId === user.organizationId`) in NestJS use case.
- Prevent double-click submissions by disabling submit while `cancelling()` signal is `true`.

## 8. Vertical Slice Plan
1. Slice 1: Additive migration + `CancelOrderUseCase` + `POST /api/v1/orders/:id/cancel` + Vitest tests.
2. Slice 2: `OrdersStore.cancelOrder()` + `CancelOrderDialogComponent` (Angular Signals + BEM) + Vitest tests.
3. Slice 3: Playwright E2E test covering `PENDING` cancellation and `409` error handling.
