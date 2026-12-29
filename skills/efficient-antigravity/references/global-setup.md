# Global Installation, Per-Project Setup & Safety Hooks

This repository (`https://github.com/exa31/antigravity-dev-standards`) is packaged as a single native Antigravity plugin (**`dev-standards`**) containing:

- **5 Always-On Rules** (`rules/*.md`) — active on every turn across every workspace where the plugin is enabled.
- **7 Specialist On-Demand Skills** (`skills/*/SKILL.md`) — loaded progressively only when relevant.
- **Opt-In Safety Hooks** (`hooks/`) — optional `PreToolUse` guardrails (inactive unless installed explicitly).

---

## 1. Global Install (Any Device, Zero Copy-Paste)

**Windows PowerShell:**
```powershell
git clone https://github.com/exa31/antigravity-dev-standards.git "$env:USERPROFILE\.gemini\config\plugins\dev-standards"
```

**macOS / Linux:**
```bash
git clone https://github.com/exa31/antigravity-dev-standards.git ~/.gemini/config/plugins/dev-standards
```

**Update later:**
```powershell
git -C "$env:USERPROFILE\.gemini\config\plugins\dev-standards" pull
```

---

## 2. Per-Project Install (Share With Teams via Git)

To apply this plugin only to a specific repository (e.g., Project A):

```bash
# Recommended: Git submodule
git submodule add https://github.com/exa31/antigravity-dev-standards.git .agents/plugins/dev-standards

# Alternative: standalone clone
git clone https://github.com/exa31/antigravity-dev-standards.git .agents/plugins/dev-standards
```

Teammates cloning Project A run:
```bash
git clone --recurse-submodules <project-a-url>
# or in an existing clone:
git submodule update --init
```

---

## 3. Local Development Mode (Windows Directory Junction)

When editing this repository locally, link Antigravity directly to your working tree with zero copying:

```powershell
# Default: creates Directory Junction (~/.gemini/config/plugins/dev-standards -> repo root)
.\install-global.ps1

# Fallback: copy plugin files instead of linking
.\install-global.ps1 -Copy

# Opt in to global PreToolUse safety hooks
.\install-global.ps1 -IncludeHooks
```

---

## 4. Plugin Structure

```text
antigravity-dev-standards/
├── plugin.json                # Native plugin manifest (name: dev-standards)
├── README.md
├── install-global.ps1         # Optional Windows junction/copy helper
├── rules/                     # 5 always-on rules (trigger: always_on)
│   ├── edge-case-and-impact-audit.md
│   ├── no-fluff-clear-comms.md
│   ├── real-verification-proof.md
│   ├── reuse-before-writing.md
│   └── stay-in-lane-and-ask.md
├── skills/                    # 7 specialist on-demand skills
│   ├── clean-code-refactor/SKILL.md
│   ├── creative-ui-design/SKILL.md
│   ├── doc-architect/SKILL.md
│   ├── efficient-antigravity/SKILL.md
│   ├── git-workflow/SKILL.md
│   ├── root-cause-analysis/SKILL.md
│   └── secret-and-config-safety/SKILL.md
└── hooks/                     # Opt-in only (not loaded automatically)
    ├── hooks.json
    └── safety-guard.ps1
```

---

## 5. Opt-In Safety Hooks (`hooks/`)

- **`hooks/hooks.json`**: Registers `setup-safety-guard` on `run_command|read_file`.
- **`hooks/safety-guard.ps1`**:
  - **Denies** `read_file` on `.env` / `.dev.vars` secret files (allows `.example`, `.sample`, `.template`).
  - **Denies** `run_command` attempts to dump raw `.env` / `.dev.vars` contents via `cat`, `type`, `Get-Content`, `gc`, `more`, `head`, or `tail`.
  - **Prompts (`ask`)** on destructive Git commands (`git push --force`, `git push -f`, `git reset --hard`, `git clean -f`, `--no-verify`).
  - **Allows** everything else and fails open on unexpected input.

If `$env:USERPROFILE\.gemini\config\hooks.json` already exists, `install-global.ps1 -IncludeHooks` refuses to overwrite it — merge the `setup-safety-guard` entry manually and copy `safety-guard.ps1` beside `hooks.json`.

---

## 6. Validation

```bash
agy plugin validate https://github.com/exa31/antigravity-dev-standards
```
