---
name: performance-and-query-audit
description: >-
  Diagnose and optimize database queries, N+1 loops, missing indexes, memory
  leaks, caching strategies, and frontend bundle/render bottlenecks. Use when
  investigating slow endpoints, heavy DB usage, sluggish UI interactions, or
  high resource consumption. Don't use for premature micro-optimization
  without a measurable bottleneck.
---

# Performance & Query Audit

Measure first, optimize the real bottleneck, and measure again. Never add complex caching or clever code without confirming actual cost.

---

## 1. Measure Before Changing

- Capture a concrete baseline first: endpoint latency, query count/time, `EXPLAIN ANALYZE`, memory snapshot, or bundle size breakdown.
- Fix the **largest single bottleneck** before touching minor inefficiencies.

---

## 2. Database & Backend Traps

- **N+1 Queries**: Queries executed inside loops (`for (const id of ids) await db.find(id)`). Replace with batched `WHERE id IN (...)`, joins, or dataloader patterns.
- **Missing / Misordered Indexes**: Check `WHERE`, `JOIN`, and `ORDER BY` columns via `EXPLAIN ANALYZE` (watch for sequential scans on large tables). Put equality filters before range filters in composite indexes.
- **Over-fetching & Unbounded Reads**: Select only required columns; enforce pagination (prefer cursor pagination for large changing datasets).
- **Synchronous Blocking**: Avoid blocking the event loop/main thread with sync file I/O, heavy JSON parsing, or CPU loops inside request handlers.
- **Memory & Resource Leaks**: Ensure DB connections, streams, timers, abort controllers, and event listeners are cleaned up on completion/unmount/error.

---

## 3. Caching Discipline

Only cache when data is expensive and read-heavy:
- Define **TTL**, **cache key scope** (include `tenantId`/`userId` to prevent cross-user data leaks!), and **explicit invalidation** on writes.
- Guard hot keys against thundering herd / stale reads when consistency matters.

---

## 4. Frontend Payload & Render Efficiency

- Lazy-load heavy routes, charts, and editors; inspect bundle bloat before adding dependencies.
- Resize/compress images (`webp`/`avif`), set explicit dimensions, and virtualize huge lists (>500 rows).
- Avoid accidental re-render cascades from unstable object/callback props or redundant `useEffect`/watcher fetch loops.

---

## 5. Report Format

State: **Baseline metric** → **Root bottleneck** → **Minimal fix** → **After metric** (real observed numbers).
