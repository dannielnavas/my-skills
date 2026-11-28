# Feature Spec: Good Example

## 1. Goal & Context
Solve order cancellation.

## 2. Non-Goals
No partial refunds.

## 3. Acceptance Criteria
- Given a pending order, when an operator cancels it, then status becomes CANCELLED.

## 4. API Contract
POST /api/v1/orders/:id/cancel

## 5. Data Model & Migrations
Additive cancelled_at column.

## 6. UI States
Loading, empty, error, success defined.

## 7. Edge Cases & Security
Tenant ownership checked.

## 8. Vertical Slice Plan
Slice 1: Backend + UI + Vitest.
