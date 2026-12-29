---
name: pr-and-code-review
description: >-
  Senior-level pull request and diff review focused on correctness, edge cases,
  security, data integrity, maintainability, and local convention parity. Use
  when reviewing PRs, git diffs, branches, or proposed code changes. Don't use
  for writing new features from scratch or style-only formatting passes.
---

# PR & Code Review Standard

Review code to catch real bugs, regressions, security flaws, and maintenance hazards — not to argue personal formatting preferences.

---

## 1. Review Priority Order

1. **Correctness & Edge Cases**: Logic bugs, re-entry states (cancel → re-add), off-by-one, `null`/`undefined`, timezone cutoffs, race conditions.
2. **Data Integrity & Backwards Compatibility**: Breaking API/DB changes, missing transactions, partial-failure corruption, soft-delete filter leaks.
3. **Security**: Missing auth/IDOR checks, injection, mass assignment, unsafe uploads, secret leaks, exposed server envs.
4. **Consistency & Reuse**: Re-inventing existing repo helpers/components, drifting from sibling file conventions, unrequested scope creep.
5. **Verification Quality**: Tests run against real behavior vs hollow mocks, missing regression test for bug fixes, clean diff without stray logs/reformats.
6. **Maintainability & Performance**: N+1 queries, swallowed errors (`catch {}`), `as any` hacks, needless abstraction.

---

## 2. Severity Labels (Be Explicit)

Tag every finding clearly so the author knows what blocks merge:
- **`[Blocker]`**: Bug, data loss, security hole, breaking contract, or missing real verification — must fix before merge.
- **`[Suggestion]`**: Meaningful improvement to clarity, edge-case safety, or reuse — strongly recommended.
- **`[Nit]`**: Minor optional polish — never block merge on nits.

---

## 3. Finding Format

Keep each finding short, factual, and actionable:
- **Location**: clickable file path + line range
- **Issue**: What breaks and under what condition (concrete trigger)
- **Fix**: Minimal recommended change (or short snippet)

Start the review with a **1–2 sentence verdict** (`Approve`, `Approve with suggestions`, or `Request changes`) plus a brief list of what looked solid. Never fabricate issues just to leave comments.
