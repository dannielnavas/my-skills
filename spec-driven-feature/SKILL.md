---
name: spec-driven-feature
description: >-
  Transform vague requirements or user stories into concise, unambiguous
  full-stack technical specifications before writing code. Use when starting a
  new feature, scoping an epic, aligning Angular and NestJS contracts, defining
  acceptance criteria and edge cases, or slicing work vertically. Do NOT use
  for small UI-only bug fixes, isolated Angular refactors, or quick CI/Docker
  tweaks that do not need a formal spec.
---

# Spec-Driven Feature Design

Never write production code from an ambiguous requirement. Use this skill to produce a crisp, testable, full-stack technical specification that aligns **API contracts**, **data models**, **UI states**, **edge cases**, and **vertical task slices** before implementation begins.

---

## Non-Negotiable Rules

1. **Spec Before Code**: Every non-trivial feature starts with a written spec covering Goal, Non-Goals, Acceptance Criteria, API Contract, Data Model, UI States, and Edge Cases.
2. **Explicit Non-Goals**: Always document what is *out of scope* to prevent scope creep during implementation.
3. **Contract First**: Define exact HTTP endpoints, request/response DTOs, status codes, and error shapes before touching Angular or NestJS code.
4. **All Four UI States**: Every view or async interaction must specify `loading`, `empty`, `error`, and `success` states—never design only the happy path.
5. **Testable Acceptance Criteria**: Write acceptance criteria in verifiable Given/When/Then format that map directly to Vitest and Playwright/Cypress tests.
6. **Vertical Slices Over Horizontal Layers**: Break implementation into thin end-to-end slices (API + UI + Test) that can be merged independently in small PRs.

---

## Specification Workflow

### 1. Clarify Intent and Scope
- Extract the business problem, target user persona, and measurable success outcome.
- List **Non-Goals** and open questions; resolve blocking ambiguities before coding.

### 2. Define the Shared Contract (Backend ↔ Frontend)
- Specify HTTP method, route, auth/role requirements, query/path params, request payload, response payload, and error codes (RFC 9457 Problem Details).
- Align exact field names, nullability, pagination format, and ISO-8601 date strings so NestJS DTOs and Angular models match 1:1.

### 3. Model Data and State Transitions
- Document database entities, constraints, indexes, and migration impact (additive vs. breaking).
- Define valid state transitions and idempotency rules for mutations.

### 4. Specify UI States & Edge Cases
- Document `loading`, `empty`, `error` (recoverable vs. fatal), and `success` behaviors.
- Enumerate edge cases: permissions/403, network timeout, duplicate submission, concurrent edits, pagination boundaries, and empty search results.

### 5. Slice into Small Deliverable Tasks
- Break the spec into vertical slices (1–3 hours each, < 400 lines per PR).
- Read [spec-template.md](./references/spec-template.md) and [vertical-slicing.md](./references/vertical-slicing.md).
- Review [feature-spec-orders.md](./examples/feature-spec-orders.md) for a complete Angular + NestJS example.

### 6. Validate Spec Completeness
- Run the spec linter before starting implementation:
  ```bash
  ./scripts/audit-spec.sh <path-to-spec.md>
  ```

---

## Adapting to Existing Projects

- **Inspect Before Proposing**: Check `package.json`, existing docs/ADRs, API routes, and folder conventions in the target repo so the spec reflects real paths, stack versions, and naming.
- **Respect Installed Versions & Dependencies**: Anchor contracts, migrations, and UI states to the frameworks and libraries already installed—do not spec new tools unless explicitly requested.
- **Stay Within Scope**: Keep Non-Goals explicit and avoid proposing repo-wide architectural rewrites inside a feature spec.
- **Report Real Verification**: Report whether `./scripts/audit-spec.sh` was executed and its real output; never claim validation passed without running it.

---

## Reference Index

| Topic | Reference |
| :--- | :--- |
| Full-stack technical specification template | [references/spec-template.md](./references/spec-template.md) |
| Vertical slicing & PR sizing guidelines | [references/vertical-slicing.md](./references/vertical-slicing.md) |

## Examples & Scripts

- [examples/feature-spec-orders.md](./examples/feature-spec-orders.md) — Complete full-stack spec for an Orders feature (NestJS + Angular)
- [scripts/audit-spec.sh](./scripts/audit-spec.sh) — Automated completeness check for feature specs

---

Verified with: TODO (stack-agnostic template; confirm target project stack versions before implementation) (2026-11-27)
