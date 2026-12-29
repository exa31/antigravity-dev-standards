---
name: test-strategy-and-e2e
description: >-
  Pragmatic anti-mock testing strategy covering pure unit tests, real-DB API
  integration tests, focused browser E2E flows, and flaky-test elimination.
  Use when designing test suites, adding missing test coverage, or fixing
  flaky tests. Don't use for ad-hoc one-off manual verification only (use
  real-verification-proof rule).
---

# Pragmatic Test Strategy & E2E Design

Favor tests that catch **real production failures** over high line-coverage metrics built on fake mocks.

---

## 1. The Anti-Mock Test Pyramid

1. **Pure Unit Tests (Fastest, Most Isolated)**
   - Test pure domain logic: pricing, tax/discount rounding, state-transition guards, parsers, date/timezone math, validators.
   - Zero mocks needed when business rules are extracted into pure functions.
2. **Real Integration Tests (Highest ROI)**
   - Hit real API handlers/routes against a real local/test database (clean up via transaction rollback or isolated test records/schema).
   - Cover constraints, soft-delete re-entry (cancel → re-add), auth/IDOR rejections, transactions, and query filters.
   - Mock/simulate **only** external third-party vendors (sandbox or realistic callback payload).
3. **Focused Browser E2E (Critical Journeys Only)**
   - Cover the small set of flows that break the business if down (login, core create/edit/cancel flow, checkout/payment simulation, key validation errors).
   - Assert user-visible outcomes and reload persistence — never brittle CSS classes or arbitrary `sleep()`.

---

## 2. Writing High-Signal Tests

- **Arrange → Act → Assert** with one clear behavioral expectation per test.
- **Bug fixes = regression test first**: Reproduce the exact failing case (watch it fail), apply the fix, then confirm it passes.
- **Cover boundaries explicitly**: empty input, `0`/negative, duplicate submit, unauthorized user, already-canceled record.
- **Never weaken assertions** or skip failing tests to turn CI green.

---

## 3. Eliminating Flaky Tests

- Replace fixed sleeps (`waitForTimeout(2000)`) with explicit condition waits (network response, visible element, DB state).
- Isolate shared mutable state (unique test IDs, per-test cleanup, deterministic clock/timezone injection where relevant).
- Ensure tests pass when run **individually and in parallel**.
