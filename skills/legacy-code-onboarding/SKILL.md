---
name: legacy-code-onboarding
description: >-
  Structured rapid onboarding for unfamiliar or legacy codebases before making
  edits, mapping entry points, data flow, auth chains, high-risk hotspots, and
  characterization tests. Use when entering a new repo, analyzing legacy
  modules, or preparing safe edits in undocumented code. Don't use for greenfield
  empty projects.
---

# Legacy Codebase Onboarding

Understand how the system *actually* runs before changing a line — legacy repos often hide business rules inside side effects, triggers, or undocumented conventions.

---

## 1. Fast 5-Step Codebase Map

1. **Manifests & Runtime**: Inspect root manifests (`package.json`, `pubspec.yaml`, `pyproject.toml`, `go.mod`, `Cargo.toml`), lockfiles, Docker/CI configs, and `.env.example` (never live `.env` values).
2. **Entry Points**: Locate HTTP/RPC servers, route registries, frontend routers, CLI entrypoints, background workers, and cron schedules.
3. **Data Layer**: Read schema/migrations, ORM models, soft-delete conventions, and DB triggers/views that mutate state invisibly.
4. **Cross-Cutting Chain**: Trace auth/session middleware, error handlers, validation helpers, logging, and shared UI primitives.
5. **High-Risk Hotspots**: Identify files with high churn (`git log --stat -n 20` or large tangled modules), raw SQL, money/inventory math, and external vendor calls.

---

## 2. Tracing One End-to-End Slice

Before planning edits, trace **one real user action** from entry to persistence and back:
`UI / Client → Route → Middleware/Auth → Validation → Service/Domain → DB / External API → Response → UI Render`

Note every local convention encountered (naming, error envelopes, state patterns) so upcoming edits stay indistinguishable from the repo.

---

## 3. Changing Legacy Code Safely

- **Write characterization tests first** on fragile/untested code to lock down current observable outputs before refactoring or extending.
- **Avoid drive-by modernization**: Don't swap libraries, rewrite style, or reorganize folders unrelated to the task.
- **Document non-obvious discoveries** (e.g., hidden triggers, gotchas) briefly in your final note — or in `docs/plans/` / `docs/changes/` if those folders exist.
