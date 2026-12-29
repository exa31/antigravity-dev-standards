---
name: clean-code-refactor
description: >-
  Behavior-preserving code refactoring patterns, scope discipline, and
  anti-over-engineering guardrails. Use when restructuring complex functions,
  untangling nesting, reducing meaningful duplication, or modernizing legacy
  modules without changing behavior. Don't use for adding new features or
  fixing bugs in the same pass.
---

# Clean Code & Safe Refactoring Standards

Refactoring means restructuring existing code **without changing its observable behavior** (*Zero Behavioral Regression*). Keep changes focused, minimal, and strictly scoped.

---

## 1. Prime Directive & When NOT to Refactor

> [!IMPORTANT]
> Never mix functional behavior changes (features or bug fixes) with refactoring in the same pass or commit.

### Skip Refactoring When:
- **Out of scope**: Do not perform drive-by rewrites of unrelated files while completing a small task.
- **Code is scheduled for deletion**: Don't polish code that is about to be replaced.
- **Zero safety net on complex legacy code**: Write characterization tests first to lock down existing behavior before restructuring.

---

## 2. Rule of Three & Anti-Over-Engineering

- **Rule of Three**: Tolerate a small duplication twice; extract a shared abstraction only when the same concept repeats **3+ times with the same reason to change**.
- **Avoid speculative indirection**: Do not introduce factory layers, generic base classes, or config flags for hypothetical future requirements.
- **Clarity over cleverness**: Prefer explicit, readable control flow over dense one-liners or magic abstractions.

---

## 3. High-Value Tactical Refactors

| Code Smell | Practical Cure |
| :--- | :--- |
| **Deep nesting (3–4+ levels)** | **Guard clauses & early returns**: handle invalid/boundary cases upfront and return/throw early. |
| **God functions mixing I/O, rules & formatting** | **Extract by level of abstraction**: keep orchestration readable; isolate pure calculation helpers. |
| **Magic numbers / raw status codes** | **Named constants or typed unions/enums** (e.g., `const ONE_DAY_MS = 24 * 60 * 60 * 1000`). |
| **Long positional boolean flags** | **Options object or explicit functions** (`createUser({ name, isAdmin: true })`). |
| **Copy-pasted business rules (3+ sites)** | **Pure shared utility** (deterministic, no side effects, trivially testable). |

---

## 4. Behavioral Equivalence Checklist

Before declaring a refactor complete, confirm none of these shifted unintentionally:
- [ ] **Public signatures**: Function/method names, parameter shapes, and return types remain compatible.
- [ ] **Error semantics**: Same error types/codes/messages are thrown on invalid inputs.
- [ ] **Boundary edge cases**: `null`, `undefined`, empty arrays/strings, zero, and negative values behave identically.
- [ ] **Side-effect & async ordering**: Mutations, logs, retries, and `await` sequencing are preserved.

---

## 5. The 4-Step Safe Refactoring Protocol

1. **Safety Net**: Run existing tests; for untested legacy paths, add **characterization tests** capturing current outputs first.
2. **Small Increments**: Apply one cohesive refactor at a time (e.g., extract one helper or flatten one branch).
3. **Verify Immediately**: Run fast static checks and targeted tests after each step.
4. **Diff Review**: Audit the diff to confirm zero unrelated churn or hidden behavioral drift.
