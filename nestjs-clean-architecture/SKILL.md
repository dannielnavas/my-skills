---
name: nestjs-clean-architecture
description: >-
  Expert guide for building and refactoring maintainable NestJS backends using
  modular domain boundaries, thin controllers, explicit use cases, strict DTO
  validation, RFC 9457 errors, typed config, and safe DB migrations. Use when
  creating or auditing NestJS modules, endpoints, services, repositories, or
  guards. Do NOT use for Angular UI/Signals tasks (use angular-signals-expert),
  WCAG accessibility, or Docker/GitHub Actions pipelines.
---

# NestJS Clean Architecture

Use this skill to design, build, refactor, and audit production **NestJS** applications with strict domain boundaries, predictable error contracts, zero business logic in controllers, and safe database access.

---

## Non-Negotiable Rules

1. **Domain-First Modules**: Organize code under `src/modules/<domain>/` with explicit layers (`presentation/`, `application/`, `domain/`, `infrastructure/`). Never dump all controllers/services into flat root folders.
2. **Thin Controllers**: Controllers only handle HTTP concerns (routing, DTO parsing, status codes, Swagger decorators, calling a single use case/service). Zero business rules and zero direct ORM/database calls inside controllers.
3. **Strict Input Validation & Whitelisting**: Enable global `ValidationPipe({ whitelist: true, forbidNonWhitelisted: true, transform: true })`. Never accept raw `any` or untyped `@Body()` objects, and never expose ORM entities directly as HTTP responses—always map to response DTOs.
4. **Typed Configuration Only**: Never read `process.env` directly inside services or controllers. Validate env vars at startup (Zod/Joi) and inject a typed `ConfigService` or domain config token.
5. **Standardized Error Handling**: Throw semantic domain/HTTP exceptions and format all errors via a global exception filter following RFC 9457 (`type`, `title`, `status`, `detail`, `instance`). Never leak stack traces or SQL errors to clients.
6. **Safe Database & No N+1**: Wrap multi-step mutations in explicit transactions, paginate all list endpoints, use additive zero-downtime migrations, and avoid N+1 query loops.

---

## Implementation Workflow

### 1. Place Code in the Right Module Layer
- Keep shared technical concerns (config, logging, global filters, auth guards, DB client) in `src/core/`.
- Isolate each business capability in `src/modules/<domain>/` with strict exports in `<domain>.module.ts`.
- Read [modular-architecture.md](./references/modular-architecture.md).

### 2. Define Input/Output DTOs First
- Create explicit request DTOs with `class-validator` + `@ApiProperty()` decorators and explicit response DTOs/mappers.
- Never return password hashes, internal flags, or raw ORM entities.
- Review [create-order.dto.ts](./examples/create-order.dto.ts) and [validation-and-errors.md](./references/validation-and-errors.md).

### 3. Implement Thin Controller + Focused Use Case
- Controller delegates directly to an injectable use case (`CreateOrderUseCase`) or cohesive domain service.
- Use case enforces business invariants, tenant isolation, and transaction boundaries.
- Review [orders.controller.ts](./examples/orders.controller.ts) and [create-order.use-case.ts](./examples/create-order.use-case.ts).

### 4. Enforce Safe Persistence & Transactions
- Abstract persistence behind repository interfaces or dedicated repository classes in `infrastructure/`.
- Read [database-and-transactions.md](./references/database-and-transactions.md).

### 5. Audit & Verify
- Run the automated NestJS anti-pattern audit script:
  ```bash
  ./scripts/audit-nestjs-rules.sh <path-to-src>
  ```
- Verify build (`npm run build`) and Vitest unit/integration tests pass with zero TypeScript strict errors.

---

## Adapting to Existing Projects

- **Inspect Before Proposing**: Read `package.json`, `nest-cli.json`, `tsconfig.json`, `src/main.ts`, and the existing module/ORM layout before introducing new folders or abstractions.
- **Respect Installed Versions & Dependencies**: Work with the project's existing ORM (Prisma, TypeORM, Drizzle, Mongoose), validator (`class-validator` or Zod), and logger instead of introducing competing libraries.
- **Stay Within Scope**: Do not refactor unrelated modules, global filters, or database schemas outside the task scope; introduce clean boundaries incrementally in the target domain.
- **Report Real Verification**: Report the exact commands executed (build, tests, `./scripts/audit-nestjs-rules.sh`) and their real results—never claim unexecuted checks passed, and note that the audit script checks static patterns only.

---

## Reference Index

| Topic | Reference |
| :--- | :--- |
| Domain modules, layer boundaries, DI tokens | [references/modular-architecture.md](./references/modular-architecture.md) |
| Global `ValidationPipe`, DTO mapping, RFC 9457 filter | [references/validation-and-errors.md](./references/validation-and-errors.md) |
| Repositories, transactions, pagination, zero-downtime migrations | [references/database-and-transactions.md](./references/database-and-transactions.md) |

## Code Examples & Scripts

- [examples/create-order.dto.ts](./examples/create-order.dto.ts) — Validated input DTO + explicit response DTO
- [examples/orders.controller.ts](./examples/orders.controller.ts) — Thin REST controller with Swagger and guards
- [examples/create-order.use-case.ts](./examples/create-order.use-case.ts) — Focused use case with repository abstraction and invariant checks
- [scripts/audit-nestjs-rules.sh](./scripts/audit-nestjs-rules.sh) — Automated audit script for NestJS codebases

---

Verified with: TODO (no `package.json` in repo; confirm exact `@nestjs/core`, ORM, and `class-validator` versions in target project) (2026-11-27)
