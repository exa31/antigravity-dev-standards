---
trigger: always_on
description: >-
  Search existing helpers, components, services, and installed dependencies
  before writing new code or adding packages.
---

# Reuse Before Writing

Before writing any new utility, UI component, hook/composable, service, type, or installing a package:

1. **Search first**: Check shared folders (`components/`, `utils/`, `lib/`, `helpers/`, `hooks/`, `composables/`, `services/`, `shared/`, `types/`), sibling modules, and root manifests (`package.json`, `pubspec.yaml`, `pyproject.toml`, `go.mod`, `Cargo.toml`).
2. **Follow the decision ladder in order**:
   1. **Reuse as-is**: Import and call existing code directly.
   2. **Extend cleanly**: If existing code covers ~80% of the need, add a minimal backward-compatible prop/option instead of cloning a `*V2` / `*New` copy.
   3. **Consolidate carefully**: Only unify duplicates when directly inside task scope.
   4. **Write new (last resort)**: Briefly state why nothing existing could be reused.
3. **Avoid common duplication**: Never rebuild shared UI primitives, date/currency formatters, HTTP wrappers, auth guards, or install a package when an installed dependency or native API already solves it.
