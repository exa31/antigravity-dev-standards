---
name: api-and-db-migration
description: >-
  Safe API contract design, idempotent mutations, schema validation, and
  zero-downtime database migrations. Use when designing or modifying REST/RPC
  endpoints, request/response schemas, DB tables, indexes, constraints, or
  migrations. Don't use for pure UI styling or read-only log analysis.
---

# API Contracts & Safe Database Migrations

Design API contracts and schema changes that stay backward-compatible, handle retries safely, and never corrupt live data.

---

## 1. API Contract Discipline

- **Validate at the boundary**: Parse body, params, and query strings with explicit schemas (allowlist fields — reject or strip unknown fields to prevent mass assignment).
- **Consistent error envelope**: Return appropriate HTTP status codes (`400`, `401`, `403`, `404`, `409`, `422`) with plain, actionable error messages and stable error codes — never raw stack traces.
- **Additive changes first**: Add new optional fields instead of renaming or removing existing fields in place; deprecate before breaking callers.
- **Explicit pagination & sorting**: Never return unbounded collections; cap `limit` and validate `sort` columns against an allowlist.

---

## 2. Idempotency & Soft-Delete Integrity

- **Safe retries**: For payment, order, or creation mutations, support an `Idempotency-Key` header or atomic unique constraint so duplicate requests return the existing result instead of duplicating side effects.
- **Partial unique indexes for soft-delete**: If records are canceled or soft-deleted and later re-added, use a partial unique index (e.g., `CREATE UNIQUE INDEX ... ON items (tenant_id, code) WHERE deleted_at IS NULL`) rather than a global unique constraint that blocks re-creation.
- **Server-derived totals & states**: Never trust client-supplied totals, prices, roles, or status transitions; enforce valid state transitions inside a DB transaction.

---

## 3. Expand-Contract Zero-Downtime Migrations

For non-trivial schema changes on live databases, split into safe steps:

1. **Expand**: Add new nullable columns, tables, or indexes (`CREATE INDEX CONCURRENTLY` on Postgres when supported) without breaking running code.
2. **Dual-write & backfill**: Update app code to write both old and new shapes; backfill existing rows in bounded batches.
3. **Switch reads**: Read from the new column/table once backfill is verified.
4. **Contract** (later release, after user approval): Drop deprecated columns/constraints only after all callers stop using them.

---

## 4. Migration Safety Checklist

- [ ] Forward migration tested against a real local/dev database with realistic rows (not just an empty DB).
- [ ] Destructive operations (`DROP`, `TRUNCATE`, irreversible type narrowing) explicitly approved by the user first.
- [ ] Rollback / recovery path documented (down migration or backup/restore step).
- [ ] Nullability, defaults, and foreign-key indexes verified on large tables to avoid long locks.
- [ ] Existing soft-delete filters and connected queries updated to match the new schema.
