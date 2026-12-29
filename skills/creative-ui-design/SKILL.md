---
name: creative-ui-design
description: >-
  Anti-AI-slop art direction and modern frontend UI craft. Use when designing
  or styling web interfaces, landing pages, dashboards, or components requiring
  distinctive aesthetics, expressive typography, responsive asymmetry, modern
  CSS, and WCAG AA accessibility. Don't use for backend APIs, CLI tools, or pure
  non-visual logic.
---

# Creative UI Design & Anti-AI-Slop Standards

This skill prevents bland, cookie-cutter interfaces ("AI Slop") and enforces domain-driven art direction, modern CSS craft, responsive layout discipline, and visual verification.

---

## 1. Domain-Driven Art Direction & Anti-Slop 2.0

> [!IMPORTANT]
> **Anti-Slop 2.0 Warning**: Even "Dark Obsidian + Bento Grid + glowing emerald pulse dot" has become generic AI slop when applied blindly to every product. Derive palette, density, typography, and motion directly from the product's actual domain and audience.

### Strictly Avoid These Tropes:

| Trope | Why It Fails | The Craft Cure |
| :--- | :--- | :--- |
| **Purple/Indigo Blob Glow** | Overused template aesthetic since 2023. | Intentional domain palette using `oklch()` tokens and disciplined accent ratio. |
| **Default Dark Bento + Pulse Dots** | New-wave AI slop when unrelated to the brand. | Match layout density and surface polarity (light/dark/warm) to the actual workflow. |
| **Centered Hero + 3 Identical Cards** | Predictable rhythm that flattens hierarchy. | Establish one clear focal anchor and vary scale, span, or orientation meaningfully. |
| **Raw Emojis as UI Icons** | Inconsistent across OSes and looks amateurish. | Use crisp SVG icon sets (e.g., Lucide, Phosphor, Tabler) sized on an optical grid. |
| **Decorative Fake Charts / Arbitrary Numbers** | Erodes credibility immediately. | Show real data, clearly labeled sample states, or omit fake metrics entirely. |
| **Corporate Buzzword Copy** ("Supercharge your workflow", "Next-gen AI") | Says nothing concrete. | Write specific, human copy explaining the exact mechanism or outcome. |
| **Washed-out Glassmorphism** | Low contrast and hazy depth. | Crisp `1px` borders, subtle surface contrast steps, and intentional lighting/shadows. |

---

## 2. Five Aesthetic Archetypes (Starting Points — Not Defaults)

Pick **one** archetype only if it genuinely fits the domain; adapt colors and type accordingly:

### A. Tactical Instrument (Developer tools, observability, power apps)
- Deep neutral slate surfaces, crisp hairline borders (`1px`), `font-variant-numeric: tabular-nums`, keyboard shortcut `<kbd>` hints, single sharp accent.
- Avoid sprinkling glowing neon dots on non-live labels.

### B. Editorial & Literary (Publishing, studios, portfolios, knowledge products)
- Warm ivory/paper canvas, high-contrast serif display + calm sans body, generous negative space, asymmetric column measure, ultra-thin rules instead of drop shadows.

### C. Neo-Brutalist & Indie (Creator tools, events, playful commerce)
- Crisp thick strokes (`2–3px`), hard zero-blur offset shadows, chunky display type, deliberate sticker/badge accents, tactile press offsets (`translate`).

### D. Modern Swiss & Functional (Data-heavy apps, docs, institutional tools)
- Strict monochrome grid with visible or implied structural rules, one purposeful primary strike color, clear micro-label vs display scale contrast, zero decorative fluff.

### E. Warm Humanist (Consumer wellness, education, local craft, productivity)
- Soft neutral oatmeal/sand surfaces, warm charcoal text, restrained organic shadows, rounded geometry, friendly grotesque sans.

---

## 3. Typography Rules & Curated Pairings

Load intentional font pairings (never leave raw browser defaults when designing custom UI):
1. **Editorial**: `Instrument Serif` / `Playfair Display` / `Fraunces` + `Plus Jakarta Sans`
2. **Technical**: `Space Grotesk` / `Syne` + `Geist Mono` / `JetBrains Mono`
3. **Punchy / Display**: `Cabinet Grotesk` / `Clash Display` + `General Sans` / `Satoshi`
4. **Warm Humanist**: `Plus Jakarta Sans` / `Outfit` with crisp tracking on uppercase micro-labels (`tracking-wider`)

---

## 4. Responsive Layout Discipline

- **Never leak desktop asymmetry into mobile**: Always gate visual offsets and multi-column spans to breakpoints (e.g., `md:translate-y-4`, `md:col-span-2`).
- **Variable spans on desktop, clean stack on mobile**: Avoid horizontal overflow at `375px` width.
- **Line length cap**: Keep reading prose between `55ch` and `72ch`.

---

## 5. Modern CSS & Platform Craft

Prefer native platform capabilities with progressive enhancement:
- **Color tokens**: Use `oklch()` in CSS custom properties for perceptually uniform lightness and clean hover/active shade derivation.
- **Component responsiveness**: Use `@container` queries for reusable cards/widgets instead of hardcoding viewport hacks.
- **Overlays & Menus**: Prefer native `<dialog>` and the Popover API for accessible modals, drawers, and popovers.
- **Motion**: Use View Transitions or subtle CSS transitions/scroll-driven effects where supported, always keeping motion snappy (`150–250ms` for interactions).
- **Numerals**: Apply `font-variant-numeric: tabular-nums` to KPIs, tables, timers, and prices.

---

## 6. Accessibility & Contrast Guardrails (Non-Negotiable)

- **Contrast**: WCAG AA minimum — **`4.5:1`** for normal text, **`3:1`** for large text (`≥ 24px` or `≥ 18.66px` bold) and UI controls/borders.
- **Minimum readable sizes**: Body `14–16px` (`0.875–1rem`); micro-labels/badges `≥ 12px` (avoid unreadable `9–10px` copy).
- **Focus visibility**: Every interactive control must show a clear `:focus-visible` ring — never blindly strip outlines.
- **Reduced motion**: Wrap non-essential animation in `@media (prefers-reduced-motion: reduce)` (`motion-safe:` / `motion-reduce:`).

---

## 7. Execution & Visual Verification Checklist

Before finishing any UI task:
- [ ] Palette, density, and typography fit the actual product domain (no blind purple gradients or default dark-bento clichés).
- [ ] No raw emojis used as UI icons; no fabricated placeholder metrics disguised as real data.
- [ ] Headline and microcopy state concrete value without AI buzzwords.
- [ ] Contrast meets WCAG AA, focus states are visible, and `prefers-reduced-motion` is respected.
- [ ] Asymmetric offsets are gated to `md:`/`lg:` breakpoints so mobile layouts stack cleanly.
- [ ] **Visual Verification**: Inspect both desktop (e.g., `1280px+`) and mobile (`~375px`) renders using the **Browser Subagent** (`/browser`) to catch overflow, alignment drift, or weak contrast.
