---
name: feature-spec-and-breakdown
description: >-
  Turn ambiguous requests into clear specs, flows, edge-case matrices, task
  breakdowns, and versioned plan revision logs under docs/plans/. Use before
  implementing complex features, multi-module changes, or when a plan/flow
  changes mid-implementation. Don't use for trivial one-line fixes.
---

# Feature Spec & Plan Breakdown

Lock down *what* you are building and *why* before writing code — and preserve an append-only history whenever a plan or flow evolves mid-flight.

---

## 1. Activation Rule

- **If `docs/plans/` already exists**: create/update the plan file (`docs/plans/YYYY-MM-DD-<slug>.md`) and `docs/plans/README.md` index automatically for non-trivial features or when an active plan's flow changes.
- **If `docs/plans/` does NOT exist**: ask the user in 1 short sentence before creating the folder.
- Link completed implementations from `docs/changes/` back to the relevant plan file.

---

## 2. File Layout & Index

```text
docs/plans/
├── README.md                          # Active & completed plans index
└── 2026-12-29-order-cancellation.md   # Plan + append-only Revision Log
```

```markdown
# Plans

| Date | Plan | Status | Summary |
| :--- | :--- | :--- | :--- |
| 2026-12-29 | [Order Cancellation Lifecycle](2026-12-29-order-cancellation.md) | In Progress | Cancel, refund, and re-add rules |
```

---

## 3. Plan Template (`docs/plans/YYYY-MM-DD-<slug>.md`)

```markdown
# <Feature / Initiative Title>

- **Date**: YYYY-MM-DD
- **Status**: Draft | Approved | In Progress | Completed | Superseded
- **Owner / Requestor**: <name or team>

## Goal & Non-Goals
- **Goal**: Concrete outcome this solves.
- **Non-Goals**: Explicitly out of scope for this iteration.

## User & System Flow
```mermaid
flowchart LR
    Start["User Action"] --> Validate["Validate Input & State"]
    Validate --> Write["Persist Change (Transaction)"]
    Write --> Done["Updated UI State"]
```

## Data Model & API Contract
- Schema changes, key endpoints, status transitions, and validation rules.

## Edge Cases & Assumptions
- Re-entry states (cancel → re-add), concurrency/double-submit, partial failures, non-technical user flows.
- Open questions requiring confirmation before coding.

## Acceptance Criteria
- [ ] Measurable, testable condition 1
- [ ] Measurable, testable condition 2

## Task Breakdown
1. Small ordered vertical slice 1
2. Small ordered vertical slice 2

## Plan & Flow Revision Log (Append-Only)
Never erase original decisions — append a row whenever scope or flow shifts:

| Version | Date | What Changed | Why It Changed | Impact |
| :--- | :--- | :--- | :--- | :--- |
| v1 | YYYY-MM-DD | Initial plan drafted | Baseline requirements | — |
| v2 | YYYY-MM-DD | Reactivate canceled item instead of inserting new row | Unique constraint + history preservation | Schema & cart service |
```

---

## 4. Revision Discipline

- When discovery during coding forces a flow change, append a new row (`v2`, `v3`, ...) **before** changing direction so future readers understand *why* the implementation diverged from `v1`.
- Pair with `change-journal-and-history` when implementation completes.
