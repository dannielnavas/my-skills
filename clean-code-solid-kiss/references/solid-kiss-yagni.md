# Pragmatic SOLID, KISS, YAGNI & DRY in TypeScript

Good design is not maximum abstraction—it is **minimum accidental complexity** while keeping boundaries easy to test and evolve.

---

## SOLID Applied to Angular + NestJS

| Principle | Practical Rule | Concrete Anti-Pattern |
| :--- | :--- | :--- |
| **S — Single Responsibility** | One clear reason to change per class/module | A 700-line `OrdersService` handling HTTP parsing, pricing, emails, and SQL |
| **O — Open/Closed** | Add new variants via strategy records/interfaces | Editing the same 8-branch `switch (type)` across 4 files for every new discount |
| **L — Liskov Substitution** | Subtypes/implementations honor the contract (no surprise `throw new Error('Not supported')`) | An `InMemoryRepo` that ignores tenant filters or throws on optional methods |
| **I — Interface Segregation** | Small, focused ports (`OrderReader`, `OrderWriter`) | A 25-method `DatabaseService` interface injected into a read-only widget |
| **D — Dependency Inversion** | Use cases depend on domain ports/tokens, not Prisma/TypeORM directly | Importing `PrismaClient` inside pure business logic |

---

## KISS, YAGNI & DRY (Rule of Three)

- **KISS (Keep It Simple, Stupid)**: If a plain function or `Record<Key, Handler>` solves the problem clearly, do not build an `AbstractFactoryBuilderManager`.
- **YAGNI (You Aren't Gonna Need It)**: Do not add plugin hooks, multi-currency tables, or generic base classes for hypothetical future requirements.
- **DRY — Rule of Three**:
  - 1st time: write it inline.
  - 2nd time: note the duplication; keep it separate if the two domains may diverge.
  - 3rd time (same domain rule): extract a well-named helper or domain function.
  - *Bad DRY* couples unrelated features just because two DTOs happen to share field names today.

---

## Readability & Complexity Thresholds

- **Guard clauses**: Return or throw early on invalid states instead of wrapping the entire body in nested `if` blocks.
- **Parameter objects**: When a function needs **4+ parameters** (or multiple booleans like `save(true, false)`), pass a typed `readonly` options object.
- **Composition over inheritance**: Prefer injecting collaborators or composing pure functions over multi-level `class BaseComponent extends AbstractBase`.
- **Explicit error handling**: Never silence exceptions with `catch {}`; either handle/recover explicitly, translate to a domain error, or log with context and rethrow.
