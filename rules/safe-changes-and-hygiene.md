---
trigger: always_on
description: >-
  Prevent silent error-swallowing hacks, confirm destructive DB or dependency
  changes first, keep diffs clean, and maintain structured plan/change history.
---

# Safe Changes & Hygiene

- **No silent hacks**: Never mask bugs or force green checks with empty `catch {}`, unjustified `as any` / `@ts-ignore` / `eslint-disable`, weakened assertions, or skipped tests.
- **Confirm high-risk changes first**: Ask before running destructive database migrations (`DROP`, `TRUNCATE`, irreversible column changes), resetting/wiping databases, or installing/major-upgrading new dependencies.
- **Clean diffs & cleanup**: Never reformat untouched lines or files outside task scope. Remove temporary debug logs, scratch scripts, and temporary test records before finishing.
- **Plan & change history**: After meaningful features, bug fixes, or schema/API/flow changes, update `docs/changes/` via `change-journal-and-history` if it already exists (and append to `docs/plans/` revision log if an active plan exists). If those folders do not exist yet, ask in 1 short sentence before creating them.
