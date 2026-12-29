---
name: change-journal-and-history
description: >-
  Structured implementation history tracking under docs/changes/ capturing the
  problem, before vs after state, plan/flow deviations, impacted modules,
  verification proof, and rollback notes. Use after meaningful features, bug
  fixes, refactors, or schema/API/flow changes, or when asked to document
  change history. Don't use for trivial typo or formatting-only edits.
---

# Change Journal & History

Git diffs show *which lines changed*; this skill records **why** a change was made, **what existed before vs after**, **how the flow deviated from plan**, and **what else was impacted**.

---

## 1. Activation Rule

- **If `docs/changes/` already exists** in the repo: automatically add a new entry (and update `docs/changes/README.md`) after completing a meaningful feature, bug fix, refactor, or schema/API/flow change.
- **If `docs/changes/` does NOT exist**: ask the user in 1 short sentence whether to initialize it before creating the folder.
- **Skip** trivial typo, whitespace, or comment-only edits.

---

## 2. File Layout & Naming (Zero Merge Conflicts)

```text
docs/changes/
├── README.md                         # Reverse-chronological 1-line index
├── 2026-12-29-cancel-readd-fix.md    # One file per meaningful change
└── 2026-12-30-webhook-idempotency.md
```

### `docs/changes/README.md` Index Format
```markdown
# Change History

| Date | Change | Type | Related Plan | Impact |
| :--- | :--- | :--- | :--- | :--- |
| 2026-12-29 | [Fix cancel then re-add item](2026-12-29-cancel-readd-fix.md) | Fix | [Plan](../plans/2026-12-28-cart-lifecycle.md) | Cart, totals, unique index |
```

---

## 3. Change Entry Template (`docs/changes/YYYY-MM-DD-<slug>.md`)

```markdown
# <Short Change Title>

- **Date**: YYYY-MM-DD
- **Type**: Feature | Fix | Refactor | Migration | Security | Perf
- **Scope**: <modules / routes / tables touched>
- **Related Plan**: [docs/plans/YYYY-MM-DD-<slug>.md](../plans/YYYY-MM-DD-<slug>.md) (or `None`)
- **Commit / PR**: `<sha or PR link>`

## Why / Problem Statement
What problem triggered this work, who experienced it, and why it mattered.

## Before vs After
- **Before**: Previous behavior or failure mode.
- **After**: New observable behavior.

*(Include a short Mermaid `flowchart` when control flow or state transitions changed.)*

## Plan & Flow Deviations
List any change from the original plan (or state "None — implemented as planned"):
- **Changed**: `<original flow>` → `<actual flow>`
- **Reason**: `<edge case, constraint, or requirement change discovered during work>`

## What Changed
- Concise bullet list with relative file links and 1-line purpose per file.

## Impact & Edge Cases Checked
- **Connected modules**: callers, totals, caches, jobs, exports, permissions.
- **Edge cases**: re-entry/cancel→re-add, double-submit, stale state, bad inputs, non-tech user behavior.

## Verification Proof
- Exact endpoint/command/UI flow executed and observed real result.

## Rollback & Follow-Ups
- How to safely revert if an issue appears in production, plus any deferred items.
```

---

## 4. Quality Guardrails

- Write factually from actual diffs, runtime checks, and inspected files — never fabricate commit hashes or test results.
- Never paste secrets, raw `.env` values, or personal customer data into change logs.
- Keep entries concise and scannable (one focused screen of Markdown).
