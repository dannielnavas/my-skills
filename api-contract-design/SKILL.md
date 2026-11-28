---
name: api-contract-design
description: >-
  Expert guide for designing consistent, versioned REST and OpenAPI contracts
  shared between NestJS backends and Angular frontends. Use when defining HTTP
  endpoints, pagination, filtering, RFC 9457 error responses, idempotency
  headers, or syncing TypeScript API types. Do NOT use for UI-only styling or
  accessibility bugs, internal SOLID refactoring without HTTP changes, or
  Docker and GitHub Actions configuration.
---

# API Contract Design (NestJS ↔ Angular)

Treat the HTTP API as a **first-class typed contract** between NestJS and Angular so frontend and backend evolve without breaking changes or guesswork.

---

## Non-Negotiable Rules

1. **Resource-Oriented Plural URLs & URI Versioning**: Use lowercase kebab-case plural nouns under `/api/v1/<resources>` (e.g., `/api/v1/orders`, `/api/v1/order-items`). Reserve verb sub-resources only for non-CRUD state transitions (`POST /api/v1/orders/:id/cancel`).
2. **Accurate HTTP Methods & Status Codes**: `GET` (200), `POST` (201 for create, 200 for action), `PATCH` (200 partial update), `DELETE` (204 No Content). Never return `200 OK` with `{ success: false }`.
3. **Uniform Error Format (RFC 9457)**: Every 4xx/5xx response returns `application/problem+json` with `type`, `title`, `status`, `detail`, `instance`, and optional `errors[]` for field validation.
4. **Standardized Pagination & Sorting**: All collection endpoints accept `page`, `limit` (capped), and `sort`, returning `{ data: T[], meta: { total, page, limit, totalPages } }` (or cursor metadata for streams).
5. **ISO-8601 UTC Timestamps & Minor Currency Units**: Serialize all dates as ISO-8601 UTC strings (`2026-11-27T12:00:00.000Z`) and money as integer minor units (`totalCents: 4990` + `currency: 'USD'`)—never floating-point dollars.
6. **OpenAPI as Single Source of Truth**: Annotate NestJS controllers/DTOs with `@nestjs/swagger` and generate/validate TypeScript interfaces for Angular (`openapi-typescript`) rather than hand-copying mismatched types.

---

## Contract Design Workflow

### 1. Define Endpoints & Schemas
- Follow [rest-openapi-conventions.md](./references/rest-openapi-conventions.md).
- Reuse standard envelopes from [paginated-response.ts](./examples/paginated-response.ts) and [problem-details.ts](./examples/problem-details.ts).

### 2. Enforce Backward Compatibility
- Additive changes (new optional response fields, new optional query params) are safe within `v1`.
- Renaming/removing fields or changing types requires a new version (`/api/v2/...`) or expand-and-contract deprecation window.

### 3. Audit API Contracts
- Run the contract linter against NestJS controllers/DTOs:
  ```bash
  ./scripts/audit-api-contracts.sh <path-to-src>
  ```

---

## Adapting to Existing Projects

- **Inspect Before Proposing**: Inspect `src/main.ts` (global prefix, versioning), existing controllers, OpenAPI/Swagger setup, and frontend API clients before defining new endpoint conventions.
- **Respect Installed Versions & Dependencies**: Match the project's existing error envelope, pagination format, and Swagger/OpenAPI packages; do not force new codegen tools unless requested.
- **Stay Within Scope**: Keep contract changes backward-compatible and scoped to the target endpoints—do not break existing consumers or rewrite unrelated routes.
- **Report Real Verification**: State the exact commands run (e.g., `./scripts/audit-api-contracts.sh`, contract/integration tests) and their actual results; never claim unrun checks passed.

---

## Reference Index

| Topic | Reference |
| :--- | :--- |
| REST URL design, status codes, pagination, idempotency & OpenAPI | [references/rest-openapi-conventions.md](./references/rest-openapi-conventions.md) |

## Examples & Scripts

- [examples/problem-details.ts](./examples/problem-details.ts) — Shared RFC 9457 error type for NestJS & Angular
- [examples/paginated-response.ts](./examples/paginated-response.ts) — Standard pagination query & response contract
- [scripts/audit-api-contracts.sh](./scripts/audit-api-contracts.sh) — Automated audit for NestJS API contract hygiene

---

Verified with: TODO (no `package.json` in repo; confirm exact `@nestjs/swagger` and `openapi-typescript` versions in target project) (2026-11-27)
