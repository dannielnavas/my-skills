# Database Access, Transactions, and Migrations

## Repository Pattern & Query Hygiene

- Keep all ORM queries (Prisma, TypeORM, Drizzle) inside `infrastructure/` repositories.
- Always select only the fields needed for the use case—avoid `SELECT *` on wide tables.
- **Prevent N+1 queries**: Use joins, `include`/eager loading, or batched `WHERE id IN (...)` queries instead of awaiting queries inside a `for` loop.

---

## Mandatory Pagination for Collections

Never expose an unbounded `GET /api/v1/<resources>` endpoint. Enforce a maximum page size (e.g., `limit <= 100`) and return consistent metadata:

```ts
export interface PaginatedResult<T> {
  readonly data: readonly T[];
  readonly meta: {
    readonly total: number;
    readonly page: number;
    readonly limit: number;
    readonly totalPages: number;
  };
}
```

For high-volume or real-time feeds, prefer cursor-based pagination (`cursor`, `limit`, `nextCursor`).

---

## Transactions

Wrap any operation that writes to more than one table (or performs read-modify-write on balances/inventory) in a single atomic transaction:

```ts
await this.txManager.runInTransaction(async (tx) => {
  await this.inventoryRepo.reserve(items, tx);
  await this.ordersRepo.create(order, tx);
});
```

Keep transactions short: never call external HTTP APIs or send emails inside an open DB transaction.

---

## Zero-Downtime Migrations (Expand & Contract)

1. **Expand**: Add new nullable columns or tables; deploy code that writes to both old and new fields.
2. **Backfill**: Populate historical rows in safe batches.
3. **Contract**: Switch reads to the new column, then drop the old column in a later release.

Never run destructive `DROP COLUMN` or blocking `ALTER TABLE` locks in the same deployment that still reads the old schema.
