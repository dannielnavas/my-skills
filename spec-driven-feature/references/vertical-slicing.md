# Vertical Slicing Guidelines

Horizontal slicing ("build all DB tables", then "build all backend endpoints", then "build all UI") hides integration bugs until the very end. Always slice **vertically**.

---

## What Makes a Good Vertical Slice

1. **End-to-End Value**: Touches the minimal schema, NestJS endpoint, Angular UI, and automated tests needed to prove one user capability.
2. **Reviewable Size**: Target **150–400 changed lines** per PR. If a slice grows larger, split it into a read slice and a write slice.
3. **Independently Deployable**: Safe to merge to `main` behind a route/feature flag or as an additive API without breaking existing users.

---

## Standard Slicing Pattern for Angular + NestJS

| Slice | Scope | Verification |
| :--- | :--- | :--- |
| **Slice 1: Read Path** | DB migration (additive) + NestJS `GET` endpoint + OpenAPI DTO + Angular Signal Store read + Dumb list component | Vitest unit tests (use case + store) |
| **Slice 2: Create/Update Path** | NestJS `POST`/`PATCH` + validation + Angular form + optimistic/confirmed store mutation | Vitest unit tests + API integration test |
| **Slice 3: Secondary Actions & Edge Cases** | Delete/archive, filters, empty/error polish, RBAC guards | Playwright/Cypress E2E happy path + key error case |

---

## Anti-Patterns to Avoid

- **"Just in case" abstractions**: Do not build generic CRUD frameworks in Slice 1.
- **Unaligned DTOs**: Never guess backend fields in Angular; freeze the contract in the spec first.
- **Deferred testing**: Tests belong in the same slice PR, never in a "testing PR" at the end of the sprint.
