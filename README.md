# Antigravity Dev Standards (`dev-standards`)

Shareable Google Antigravity plugin bundling **5 always-on engineering rules** and **7 specialist on-demand skills** — no manual copy-paste between projects or machines.

---

## What's Included

### 5 Always-On Rules (`rules/*.md`)
Active on every turn when the plugin is enabled:

| Rule | Purpose |
| :--- | :--- |
| `edge-case-and-impact-audit.md` | 2-pass audit for re-entry states (cancel → re-add), connected module ripples, and non-technical user POV |
| `no-fluff-clear-comms.md` | Direct, jargon-glossed responses readable by both non-technical and technical readers |
| `real-verification-proof.md` | Prove every runnable fix/feature under real runtime conditions (anti-mock; realistic sandbox/simulation only for external services) |
| `reuse-before-writing.md` | Search shared helpers, components, services, and installed dependencies before writing new code |
| `stay-in-lane-and-ask.md` | Ask before guessing on ambiguous requirements; mirror 1–2 sibling files to keep code & UI consistent |

### 7 Specialist Skills (`skills/*/SKILL.md`)
Loaded on-demand via progressive disclosure when relevant:

| Skill | Purpose |
| :--- | :--- |
| `clean-code-refactor` | Safe behavior-preserving refactors, Rule of Three, and characterization tests |
| `creative-ui-design` | Domain-driven anti-slop UI craft, modern CSS (`oklch`, `@container`, `<dialog>`), WCAG AA, and browser verification |
| `doc-architect` | Repo-verified READMEs, safe Mermaid syntax, ADRs, and changelogs |
| `efficient-antigravity` | Token economy, parallel batching, slash commands, diagnostics, and Windows PowerShell 5.1 workflows |
| `git-workflow` | Conventional Commits, destructive Git guardrails, branch hygiene, and pre-commit secret checks |
| `root-cause-analysis` | Evidence-first RCA, Two-Strike stop rule, `git bisect`, and regression tests |
| `secret-and-config-safety` | Zero `.env` leakage into AI context, client/server exposure boundaries, fail-fast config, and incident response |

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

### Option B — Per-Project (e.g., Project A, shared with your team)

Add as a Git submodule so teammates get the exact same rules automatically:
```bash
git submodule add https://github.com/exa31/antigravity-dev-standards.git .agents/plugins/dev-standards
```

Or clone standalone into a single project:
```bash
git clone https://github.com/exa31/antigravity-dev-standards.git .agents/plugins/dev-standards
```

Teammates cloning Project A run:
```bash
git clone --recurse-submodules <project-a-url>
# or in an existing clone:
git submodule update --init
```

### Option C — Local Plugin Development (Windows Directory Junction)

If you edit this repo locally and want changes reflected live in Antigravity with zero copying:
```powershell
.\install-global.ps1
```
Pass `-Copy` to copy files instead of creating a junction, or `-IncludeHooks` to opt in to global safety hooks.

---

## Optional Safety Hooks (`hooks/`)

This repository includes an opt-in `PreToolUse` safety hook pack (`hooks/hooks.json` + `hooks/safety-guard.ps1`) that:
- **Denies** reading raw `.env` / `.dev.vars` secret files (allows `.example`, `.sample`, `.template`).
- **Prompts (`ask`)** before destructive or hook-bypassing Git commands (`git push --force`, `git reset --hard`, `git clean -f`, `--no-verify`).

Because it sits inside `hooks/` rather than the plugin root, it is **not** activated automatically. Enable it globally via:
```powershell
.\install-global.ps1 -IncludeHooks
```

---

## Validation

```bash
agy plugin validate https://github.com/exa31/antigravity-dev-standards
```
