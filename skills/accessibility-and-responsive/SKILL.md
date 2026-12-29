---
name: accessibility-and-responsive
description: >-
  Deep WCAG AA accessibility and multi-breakpoint responsive layout auditing
  covering keyboard navigation, focus traps, ARIA semantics, contrast, touch
  targets, and mobile overflow checks. Use when auditing or hardening UI
  accessibility and responsiveness. Don't use for backend code or initial
  aesthetic art direction (use creative-ui-design).
---

# Accessibility & Responsive Layout Audit

Ensure interfaces work reliably for keyboard users, screen readers, touch devices, and narrow mobile viewports.

---

## 1. Semantic HTML & Keyboard Discipline

- Use native interactive elements (`<button>`, `<a href>`, `<input>`, `<label>`, `<dialog>`) instead of clickable `<div>` / `<span>`.
- Every control must be reachable and operable via keyboard (`Tab`, `Shift+Tab`, `Enter`, `Space`, `Arrow` keys where appropriate).
- Never strip `:focus-visible` outlines without providing an equally clear high-contrast replacement.
- **Modals & Drawers**: Trap focus inside while open, close on `Escape`, and restore focus to the trigger element on close.

---

## 2. ARIA & Screen Reader Hygiene

- First rule of ARIA: do not add ARIA if a native HTML element already provides the role and behavior.
- Give icon-only buttons an explicit `aria-label`; give informative images descriptive `alt` text (`alt=""` for purely decorative images).
- Link inputs to visible `<label for>` elements and connect inline errors via `aria-describedby` / `aria-invalid`.
- Announce async status updates (toasts, form errors, live counts) via `role="status"` / `role="alert"` (`aria-live`).

---

## 3. Visual Contrast & Touch Targets

- **Contrast (WCAG AA)**: `>= 4.5:1` for normal text, `>= 3:1` for large text (`>= 24px` or `>= 18.66px` bold) and meaningful UI boundaries/icons.
- **Never rely on color alone** to convey error, warning, or success — pair with icon or text.
- **Touch targets**: Minimum `44×44px` hit area for primary mobile buttons/links; avoid crammed adjacent links.
- **Reduced motion**: Respect `@media (prefers-reduced-motion: reduce)`.

---

## 4. Responsive Viewport Verification

Inspect live rendered pages via the **Browser Subagent** (`/browser`) at:
- **Mobile (`375px`)**: Zero horizontal overflow, readable text (`>= 14–16px` body), clean stacking (no leaked desktop offsets/spans), reachable CTAs.
- **Tablet (`768px`)**: Balanced grids and usable navigation.
- **Desktop (`1280px+`)**: Constrained prose line length (`55–72ch`) and balanced whitespace.
