---
name: root-cause-analysis
description: >-
  Systematic Root Cause Analysis (RCA) and evidence-first debugging methodology.
  Use when diagnosing unexpected errors, tricky bugs, regressions, stack
  traces, flaky tests, or race conditions across any stack. Don't use for
  straightforward new feature implementation or stylistic refactors.
---

# Systematic Root Cause Analysis (RCA) & Debugging

This skill enforces evidence-first troubleshooting and eliminates trial-and-error code churn and superficial symptom patching.

---

## The Golden Rule of Debugging

> [!CAUTION]
> **Never modify application code until you can explain the exact mechanism of failure.**
> If you cannot state why it broke, you cannot trust that your edit actually fixed it.

---

## 1. Anti-Loop / Stop-Condition Rule

> [!WARNING]
> **Two-Strike Rule**: If **2 consecutive hypotheses or fix attempts fail**, **STOP editing application code immediately**. Switch to observability: add targeted diagnostic logging, shrink the reproduction further, or run `git bisect`. Do not blindly try a third patch.

---

## 2. The 4-Phase RCA Protocol

```mermaid
flowchart LR
    Phase1["1. Reproduce"] --> Phase2["2. Trace and Isolate"]
    Phase2 --> Phase3["3. Hypothesize and Verify"]
    Phase3 --> Phase4["4. Surgical Fix and Regression Test"]
```

### Phase 1: Deterministic Reproduction
1. Capture the exact inputs, sequence of steps, and environment required to trigger the failure.
2. Note whether it is deterministic or intermittent (concurrency, timing, cache, external service).
3. Shrink it to a **Minimal, Complete, and Verifiable Example (MCVE)** or failing test case.

### Phase 2: Trace & Isolate (Zero Guessing)
1. Read the stack trace from the **innermost failing frame** up to application code.
2. Inspect the exact failing line and surrounding state at failure time.
3. Use targeted isolation techniques when the cause is non-obvious:
   - **Differential debugging**: Compare one working case against one failing case (inputs, headers, env key names, versions).
   - **Binary search for regressions**: Use `git bisect` between a known-good commit and the failing commit.
   - **Concurrency / cache checks**: Look for stale caches, missing `await`, uncancelled async work after unmount, or shared mutable state.
4. Classify the failure:
   - **Null / Type mismatch** · **State desync / race condition** · **Contract / schema violation** · **Environment / config drift**.

### Phase 3: The 5-Whys Diagnostic Method
Drill past the surface symptom to the systemic cause:
- *Why did the endpoint return 500?* → `item.imageUrl` was `undefined`.
- *Why was `imageUrl` `undefined`?* → The object-storage upload returned `null`.
- *Why did the upload return `null`?* → The service rejected the payload for exceeding its size limit.
- *Why wasn't it rejected earlier?* → Client validation and API error handling did not enforce or surface the limit.
- **Root Cause**: Missing shared size-limit contract and swallowed upload error.

### Phase 4: Surgical Fix & Regression Test Mandate
1. **Prove the defect first**: When practical, write a failing automated test that reproduces the exact bug.
2. **Fix the root cause**: Do not mask symptoms with loose `try/catch`, silent fallbacks (`|| ''`), or disabling checks.
3. **Verify cleanly**: Confirm the new regression test passes AND run adjacent tests/static checks for zero regressions.
4. **Clean up**: Remove any temporary debug logs or scratch scripts added during investigation.

---

## 3. Post-Mortem Incident Template

For critical or non-obvious defects, record:

```markdown
### Incident / Bug Post-Mortem

- **Symptom**: Observed error, crash, or wrong output.
- **Trigger**: Specific input, timing, or environment state.
- **Root Cause**: Underlying flaw in logic, state, or contract.
- **Resolution**: Minimal fix applied.
- **Prevention**: Regression test, assertion, or validation added.
```
