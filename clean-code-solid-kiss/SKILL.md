---
name: clean-code-solid-kiss
description: >-
  Pragmatic TypeScript design and refactoring guide applying SOLID, KISS,
  YAGNI, DRY (Rule of Three), composition over inheritance, and low-complexity
  hygiene across Angular and NestJS. Use when refactoring God classes, reducing
  complexity, or reviewing maintainability. Do NOT use for Angular Signals/BEM
  API migrations (use angular-signals-expert), writing test suites (use
  testing-vitest-e2e), or Docker/CI pipeline setup.
---

# Clean Code: SOLID, KISS & YAGNI (TypeScript)

Write simple, readable, extensible **TypeScript** across Angular and NestJS—balancing **SOLID** architecture with **KISS** and **YAGNI** so code stays maintainable without over-engineering.

---

## Non-Negotiable Rules

1. **KISS & YAGNI First**: Choose the simplest design that satisfies today's requirements. Never build speculative frameworks, generic CRUD factories, or unused abstractions *"just in case"*.
2. **SRP (Single Responsibility)**: Each class, function, component, or service has one clear reason to change. Split God classes into cohesive domain units (thin controller + focused use case + repository; smart container + dumb UI).
3. **OCP & Composition Over Inheritance**: Extend behavior via small composable functions, strategy maps, or injected interfaces—avoid deep `extends` class hierarchies and growing `if/else` or `switch` chains for domain variants.
4. **ISP & DIP at Boundaries**: Depend on small, role-specific interfaces/ports at external boundaries (DB, HTTP, payment gateways) rather than fat concrete clients. Never force callers to implement unused methods.
5. **DRY with the Rule of Three**: Duplicate small local logic once or twice rather than creating a wrong premature abstraction; extract shared helpers only when the same concept repeats 3+ times with a single source of truth.
6. **Readable, Low-Complexity Code**: Prefer guard clauses (early returns) over deep nesting, parameter objects over 4+ positional arguments, strict types over `any`/`@ts-ignore`, and explicit error handling (never empty `catch {}` blocks).

---

## Refactoring & Design Workflow

### 1. Identify the Real Smell Before Refactoring
- Look for God services/components, nested conditionals (> 3 levels), long parameter lists, duplicated business rules, or tight coupling to concrete I/O.
- Read [solid-kiss-yagni.md](./references/solid-kiss-yagni.md).

### 2. Apply Minimal, Behavior-Preserving Steps
- Extract pure domain logic into small, testable functions or strategy objects with explicit types.
- Review [pricing-strategy-solid.ts](./examples/pricing-strategy-solid.ts) for an OCP + DIP + KISS example.
- Keep existing tests green after every step (or add characterization tests before refactoring).

### 3. Audit Clean-Code Anti-Patterns
- Run the automated static checker against the target source directory:
  ```bash
  ./scripts/audit-clean-code.sh <path-to-src>
  ```

---

## Adapting to Existing Projects

- **Inspect Before Proposing**: Read `tsconfig.json`, ESLint/Prettier rules, and existing module patterns before introducing new helpers or abstractions.
- **Respect Installed Versions & Dependencies**: Use native TypeScript and project utilities rather than adding utility libraries for trivial logic.
- **Stay Within Scope**: Refactor only the files relevant to the current task; log broader tech debt as follow-up tickets instead of expanding the PR.
- **Report Real Verification**: Report the exact commands executed (`./scripts/audit-clean-code.sh`, build, tests) and real results—remember static checks catch concrete smells only and do not replace tests or code review.

---

## Reference Index

| Topic | Reference |
| :--- | :--- |
| Practical SOLID, KISS, YAGNI, DRY & complexity guidelines for TypeScript | [references/solid-kiss-yagni.md](./references/solid-kiss-yagni.md) |

## Examples & Scripts

- [examples/pricing-strategy-solid.ts](./examples/pricing-strategy-solid.ts) — Composable TypeScript pricing/discount logic (SRP, OCP, DIP, KISS)
- [scripts/audit-clean-code.sh](./scripts/audit-clean-code.sh) — Automated static checker for common TypeScript maintainability smells

---

Verified with: TODO (no `package.json` in repo; confirm exact `typescript` and ESLint versions in target project) (2026-11-27)
