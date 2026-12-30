# Antigravity Dev Standards (`dev-standards`)

Shareable, cross-platform Google Antigravity plugin bundling **6 always-on engineering rules**, **21 specialist on-demand skills**, and **opt-in Node.js safety hooks** — no manual copy-paste between projects or devices.

---

## What's Included

### 6 Always-On Rules (`rules/*.md`)
Active on every turn when the plugin is enabled (Full English; automatically matches your chat language):

| Rule | Purpose |
| :--- | :--- |
| `edge-case-and-impact-audit.md` | 2-pass audit for re-entry states (cancel → re-add), connected module ripples, and non-technical user POV |
| `no-fluff-clear-comms.md` | Direct, jargon-glossed responses readable by both non-technical and technical readers |
| `real-verification-proof.md` | Prove every runnable fix/feature under real runtime conditions (anti-mock; realistic sandbox/simulation only for external vendors) |
| `reuse-before-writing.md` | Search shared helpers, components, services, and installed dependencies before writing new code |
| `safe-changes-and-hygiene.md` | No silent hacks (`catch {}`, `as any`), confirm destructive DB/dependency changes, clean diffs/cleanup, and plan/change history triggers |
| `stay-in-lane-and-ask.md` | Ask before guessing on ambiguous requirements; mirror 1–2 sibling files to keep code & UI consistent |

### 21 Specialist Skills (`skills/*/SKILL.md`)
Loaded on-demand via progressive disclosure when relevant:

- **Backend, Data & Reliability**:
  - `api-and-db-migration` — API contract validation, idempotency, expand-contract zero-downtime migrations, partial unique indexes
  - `security-audit` — Practical OWASP checklist (IDOR/authz, injection, XSS/CSRF/CORS, uploads, mass assignment, rate limiting)
  - `performance-and-query-audit` — N+1 queries, missing indexes, `EXPLAIN ANALYZE`, memory leaks, caching, bundle efficiency
  - `observability-and-logging` — Structured JSON logs, correlation IDs, PII/secret redaction, health/readiness endpoints
  - `async-jobs-and-webhooks` — Idempotent queue consumers, exponential backoff + jitter, DLQ, incoming/outgoing webhook mechanics
  - `third-party-integration` — Thin vendor adapters (payments, SMS/WA, email, OAuth), timeouts, secret isolation, sandbox/callback simulation
- **Frontend, UX & Discovery**:
  - `creative-ui-design` — Domain-driven anti-slop UI craft, modern CSS (`oklch`, `@container`, `<dialog>`), visual polish
  - `form-and-ux-states` — All 5 UI states (loading, empty, error+retry, partial, success), validation parity, anti-double-submit
  - `accessibility-and-responsive` — Keyboard nav, focus traps, semantic ARIA, WCAG AA contrast, touch targets, viewport audits
  - `seo-and-web-vitals` — Technical SEO metadata, JSON-LD, semantic structure, and Core Web Vitals (LCP, CLS, INP)
- **Planning, History & Review**:
  - `feature-spec-and-breakdown` — Versioned specs and append-only **Plan & Flow Revision Log** under `docs/plans/`
  - `change-journal-and-history` — Structured implementation history (*Why → Before vs After → Deviations → Impact → Proof → Rollback*) under `docs/changes/`
  - `pr-and-code-review` — Senior diff/PR review prioritizing correctness, edge cases, security, and local consistency
  - `test-strategy-and-e2e` — Anti-mock test pyramid (pure unit, real-DB integration, critical browser E2E, flaky-test elimination)
  - `legacy-code-onboarding` — Rapid mapping of unfamiliar/legacy codebases and characterization tests before editing
- **Engineering Craft & Tooling**:
  - `clean-code-refactor` — Behavior-preserving refactors, Rule of Three, and characterization tests
  - `doc-architect` — Repo-verified READMEs, safe Mermaid syntax, ADRs, and changelogs
  - `efficient-antigravity` — Token economy, parallel batching, slash commands, diagnostics, and setup guides
  - `git-workflow` — Conventional Commits, destructive Git guardrails, branch hygiene, and pre-commit secret checks
  - `root-cause-analysis` — Evidence-first RCA, Two-Strike stop rule, `git bisect`, and regression tests
  - `secret-and-config-safety` — Zero `.env` leakage into AI context, client/server boundaries, fail-fast config, incident response

---

## Quick Install (Zero Copy-Paste)

### Option A — Global (all projects on any device)

**Windows PowerShell:**
```powershell
git clone https://github.com/exa31/antigravity-dev-standards.git "$env:USERPROFILE\.gemini\config\plugins\dev-standards"
```

**macOS / Linux:**
```bash
git clone https://github.com/exa31/antigravity-dev-standards.git ~/.gemini/config/plugins/dev-standards
```

**Update anytime:**
```powershell
git -C "$env:USERPROFILE\.gemini\config\plugins\dev-standards" pull
```

### Option B — Per-Project, Private (keeps project Git 100% clean)

Clone into `.agents/plugins/dev-standards` and hide it locally via `.git/info/exclude` (local-only ignore — never committed and never modifies the team's `.gitignore`):

```bash
git clone https://github.com/exa31/antigravity-dev-standards.git .agents/plugins/dev-standards
```

**Hide locally in `.git/info/exclude`:**
```powershell
# Windows PowerShell
Add-Content -Path ".git\info\exclude" -Value "`n.agents/"
```
```bash
# macOS / Linux
printf "\n.agents/\n" >> .git/info/exclude
```

> **Tip**: If you want to keep `docs/plans/` or `docs/changes/` private in a team repository as well, add those paths to `.git/info/exclude` too.

*Only if your whole team wants to share this plugin inside Git:*
```bash
git submodule add -b main https://github.com/exa31/antigravity-dev-standards.git .agents/plugins/dev-standards
git -C .agents/plugins/dev-standards checkout v1.1.0
```

### Option C — Local Development (Zero-Copy Link)

Link `~/.gemini/config/plugins/dev-standards` directly to your local clone:

```powershell
# Windows (Directory Junction; pass -Copy to copy, -IncludeHooks to opt in to hooks)
.\install-global.ps1
```

```bash
# macOS / Linux (Symlink; pass --copy to copy, --include-hooks to opt in to hooks)
chmod +x ./install-global.sh
./install-global.sh
```

---

## Opt-In Cross-Platform Safety Hooks (`extras/safety-hooks/`)

Requires **Node.js**. Not enabled automatically so plugin validation stays strictly clean (0 warnings):
- **Denies** `read_file` on `.env` / `.dev.vars` secret files (allows `.example`, `.sample`, `.template`).
- **Denies** `run_command` attempts to dump raw `.env` / `.dev.vars` values (allows key-name-only extraction).
- **Prompts (`ask`)** before:
  - Destructive/bypass Git commands (`--force`/`-f` excluding `--force-with-lease`, `reset --hard`, `clean -f`, `--no-verify`).
  - Destructive DB/filesystem commands (`DROP TABLE/DATABASE/SCHEMA`, `TRUNCATE`, `migrate reset`, `rm -rf`, `Remove-Item -Recurse -Force`).
  - Adding/installing new packages (`npm install <pkg>`, `pnpm/yarn/bun/cargo/poetry/uv add`, `flutter/dart pub add`, `pip install <pkg>`, `go get <pkg>`), while **allowing** lockfile restores (`npm install`, `npm ci`, `flutter pub get`, `pip install -r requirements.txt`).

Enable globally via `.\install-global.ps1 -IncludeHooks` (Windows) or `./install-global.sh --include-hooks` (macOS/Linux). Existing `hooks.json` files are never overwritten.

---

## Validation

```bash
agy plugin validate --strict https://github.com/exa31/antigravity-dev-standards
```

## License

[MIT](LICENSE)
