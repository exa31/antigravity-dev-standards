---
name: form-and-ux-states
description: >-
  Complete UI state coverage (loading, empty, error with retry, partial,
  success), client/server form validation parity, unsaved-changes guards, and
  anti-double-submit protection. Use when building or reviewing forms, data
  tables, dashboards, or interactive user flows. Don't use for backend-only
  APIs or pure visual typography/color styling (use creative-ui-design).
---

# Form & Complete UX State Standards

Never ship only the "loaded with data" happy path. Every interactive screen must handle waiting, emptiness, failure, and clumsy human input cleanly.

---

## 1. The 5 Required UI States

| State | Expected Behavior |
| :--- | :--- |
| **Loading** | Show a stable skeleton or inline spinner matching layout dimensions (prevent layout shift / CLS). Disable duplicate triggers while submitting. |
| **Empty** | Explain clearly why there is no data yet + provide a clear primary action (e.g., *"No items yet — Create first item"* or *"Clear filters"*). |
| **Error** | Plain-language message explaining what went wrong + **what to do next** + a working **Retry** action. Never swallow errors or show blank screens/raw stack traces. |
| **Partial / Degraded** | If one secondary widget fails, keep the rest of the page usable and mark only the failed section. |
| **Success** | Clear, non-intrusive confirmation (toast, inline banner, or updated state) and predictable post-submit navigation/reset. |

---

## 2. Form & Submission Hardening

- **Anti-double-submit**: Disable the Submit button and show a pending label (`Saving...`) immediately on submit; pair with backend idempotency where possible.
- **Validation parity**: Mirror server rules on the client for fast feedback, while keeping the server authoritative. Display errors inline next to the offending field and preserve entered values on failure (never wipe the user's form!).
- **Normalize messy inputs**: Trim leading/trailing whitespace safely, tolerate common formatting in phone/currency inputs, and clarify accepted file types/sizes *before* upload.
- **Unsaved changes guard**: Warn before navigating away or closing a dirty long form/editor.
- **Optimistic update rollback**: If updating UI before server confirmation, revert cleanly and notify the user if the request fails.

---

## 3. Destructive & Confirmation Flows

- For irreversible actions (delete, cancel order, overwrite), show an explicit confirmation naming **what** will be affected and the consequence.
- Disable confirm while in flight and prevent stale dialogs from acting on an already-changed item.
