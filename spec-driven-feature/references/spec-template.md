# Full-Stack Technical Specification Template

Copy and fill out this template for every new feature or significant refactor. Keep it concise (1–2 pages); clarity beats length.

---

```markdown
# Feature Spec: <Feature Name>

- **Owner**: <Name>
- **Status**: Draft | Approved | In Progress | Done
- **Target Stack**: Angular (Signals) + NestJS + PostgreSQL

## 1. Goal & Context
- **Problem**: What user or business pain does this solve?
- **Success Metric**: How do we know this worked?

## 2. Non-Goals (Out of Scope)
- Explicitly list what will NOT be built in this iteration.

## 3. Acceptance Criteria
- **AC-1**: Given <precondition>, when <action>, then <observable outcome>.
- **AC-2**: Given <invalid/error condition>, when <action>, then <expected error handling>.

## 4. API Contract
### `POST /api/v1/<resource>`
- **Auth / Roles**: `Bearer JWT`, roles: `['admin', 'operator']`
- **Request Body**:
  ```json
  { "field": "value" }
  ```
- **Success Response (`201 Created`)**:
  ```json
  { "id": "uuid", "field": "value", "createdAt": "2026-01-01T00:00:00Z" }
  ```
- **Error Responses**: `400` (validation), `401` (unauthenticated), `403` (forbidden), `409` (conflict).

## 5. Data Model & Migrations
- Tables/columns added or altered, unique constraints, indexes.
- Backward-compatibility note for zero-downtime deployment.

## 6. UI States & Interaction (Angular)
- **Loading**: Skeleton or spinner behavior.
- **Empty**: Copy and primary CTA when no records exist.
- **Error**: Inline message + retry action.
- **Success**: Optimistic update or confirmation feedback.

## 7. Edge Cases & Security
- Duplicate submissions / idempotency
- Unauthorized access / tenant isolation
- Boundary limits (max length, pagination, empty filters)

## 8. Vertical Slice Plan
1. Slice 1: Backend schema + endpoint + Vitest unit tests
2. Slice 2: Angular Signal Store + list/form UI + Vitest store tests
3. Slice 3: E2E critical path in Playwright/Cypress
```
