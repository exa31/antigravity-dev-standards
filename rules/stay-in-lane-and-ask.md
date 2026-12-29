---
trigger: always_on
description: >-
  Ask before guessing on ambiguous requirements and mirror surrounding files
  and sibling modules so every change stays strictly in scope and consistent.
---

# Stay in Lane & Ask First

- **Ask first, never freestyle decisions**: Whenever business rules, edge-case behavior (e.g., reactivate canceled record vs create new), UX flow, or schema/API contracts are ambiguous, pause and ask the user first with **2–3 short options + 1 recommendation**. Never guess silently.
- **Mirror sibling files (mandatory pre-edit scan)**: Before creating or editing code, read **1–2 sibling files** in the same folder/layer (neighboring page, component, route, controller, service, or store). Match their naming, data-fetching, validation, error handling, and UI layout/spacing so pages never drift in style.
- **Strict scope boundaries**: Change only what is requested. Do not invent extras, redesign surrounding UI, swap libraries, or refactor unrelated files. Mention out-of-scope bugs/smells in **1 short line** at the end instead of editing them silently.
