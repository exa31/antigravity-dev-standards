---
trigger: always_on
description: >-
  Always audit edge cases, re-entry states, connected module side effects, and
  non-technical user behavior before finishing any logic, flow, DB, or API
  change.
---

# Edge Case & Impact Audit

Never stop at the happy path. Before finishing any logic, flow, DB, or API change, run **at least 2 explicit audit passes**:
- **Pass 1**: Direct flow & state transitions.
- **Pass 2**: Connected modules/ripple effects & everyday user POV.
Keep asking *"is there another case or connected feature affected?"* until clean.

## Check Every Relevant Trap
- **Cancel / soft-delete → Re-add / re-submit**: If Item A is canceled (data still exists in DB/state) and added again — check unique constraint crashes, reactivate vs new row, stale field resurrection (price, qty, discount, notes), duplicate rows, totals, and orphaned children.
- **State, timing & partial failure**: Stale tab editing an already-changed status; rapid double-click / retry idempotency; step 1 writes DB then step 2 fails (rollback vs stuck state).
- **Boundaries & bad input**: `0`, negative, decimals/rounding, empty/whitespace-only, extreme length, Unicode, `null`/`undefined`, timezone/midnight cutoffs.
- **Connected ripple effects**: Other callers, pages/exports, shared DTOs/validators, DB constraints & soft-delete filters, totals/balances/stock, caches, background jobs, and permissions.
- **Everyday / non-technical user POV**: Slow internet spam-clicking, refresh/Back/Forward, 2 tabs at once, messy pasted inputs (spaces, symbols, wrong files), and plain-language actionable error messages.
