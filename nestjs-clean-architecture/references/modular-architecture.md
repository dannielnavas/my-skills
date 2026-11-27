# NestJS Modular Architecture

Structure NestJS backends around **bounded business modules** so each domain can evolve, be tested in isolation, and even be extracted into a separate service without rewriting business logic.

---

## Recommended Directory Layout

```text
src/
├── core/                              # Cross-cutting infrastructure (global)
│   ├── config/                        # Validated env schema + typed config provider
│   ├── database/                      # Prisma/TypeORM/Drizzle client & transaction helper
│   ├── filters/                       # Global RFC 9457 exception filter
│   ├── guards/                        # JWT auth guard, RBAC roles guard
│   ├── interceptors/                  # Structured logging, request-id correlation
│   └── health/                        # /health/live and /health/ready endpoints
├── shared/                            # Pure domain-agnostic utilities & base DTOs
│   ├── dto/                           # PaginatedResponseDto, PaginationQueryDto
│   └── utils/                         # Clock, UUID, pure helpers
├── modules/                           # Business domains
│   └── orders/
│       ├── presentation/              # Thin HTTP controllers & request/response DTOs
│       │   ├── orders.controller.ts
│       │   └── dto/
│       ├── application/               # Use cases / application services
│       │   ├── create-order.use-case.ts
│       │   └── cancel-order.use-case.ts
│       ├── domain/                    # Pure domain entities, value objects, repo ports
│       │   ├── order.entity.ts
│       │   └── orders.repository.port.ts
│       ├── infrastructure/            # ORM/SQL repository implementation & mappers
│       │   └── prisma-orders.repository.ts
│       └── orders.module.ts           # Wires DI tokens and exports ONLY public facade
├── app.module.ts
└── main.ts
```

---

## Dependency Boundary Rules

| Layer | Can Depend On | Must NEVER Depend On |
| :--- | :--- | :--- |
| `domain/` | Pure TypeScript, `shared/utils/` | NestJS HTTP, Prisma/TypeORM, `presentation/`, `infrastructure/` |
| `application/` | `domain/`, `shared/` | Express/Fastify `Request`/`Response`, raw SQL/ORM clients |
| `infrastructure/` | `domain/`, `core/database/` | `presentation/` |
| `presentation/` | `application/`, `shared/dto/` | `infrastructure/` repositories or ORM clients |

---

## Cross-Module Communication

- Never import another module's repository or internal table directly.
- Export a minimal public service/facade from `UsersModule` and import `UsersModule` in `OrdersModule`.
- For decoupled side effects (emails, billing, audit logs), emit domain events (`@nestjs/event-emitter` or a message broker) instead of creating circular module dependencies.
- Never use `forwardRef()` to mask circular dependencies—extract the shared contract or introduce an event.
