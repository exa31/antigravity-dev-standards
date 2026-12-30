# Global Installation, Per-Project Setup & Safety Hooks

This repository (`https://github.com/exa31/antigravity-dev-standards`) is packaged as a single cross-platform Antigravity plugin (**`dev-standards`**) containing:

- **6 Always-On Rules** (`rules/*.md`) — active on every turn across every workspace where the plugin is enabled.
- **21 Specialist On-Demand Skills** (`skills/*/SKILL.md`) — loaded progressively only when relevant.
- **Opt-In Cross-Platform Safety Hooks** (`extras/safety-hooks/`) — optional Node.js `PreToolUse` guardrails (inactive unless installed explicitly).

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
```bash
git -C ~/.gemini/config/plugins/dev-standards pull
```

---

## 2. Per-Project Install, Private (Keeps Project Git Clean)

Clone into `.agents/plugins/dev-standards` and hide it locally with `.git/info/exclude` (never committed, never touches the team's `.gitignore`):

```bash
git clone https://github.com/exa31/antigravity-dev-standards.git .agents/plugins/dev-standards
```

```powershell
# Windows PowerShell
Add-Content -Path ".git\info\exclude" -Value "`n.agents/"
```

```bash
# macOS / Linux
printf "\n.agents/\n" >> .git/info/exclude
```

> If you also keep `docs/plans/` or `docs/changes/` privately in a team repo, add those paths to `.git/info/exclude` as well.

*Only if your whole team wants to share this plugin inside Git:*
```bash
git submodule add -b main https://github.com/exa31/antigravity-dev-standards.git .agents/plugins/dev-standards
git -C .agents/plugins/dev-standards checkout v1.1.0
```

---

## 3. Local Development Mode (Zero-Copy Link)

**Windows PowerShell (Directory Junction):**
```powershell
.\install-global.ps1                  # Link (zero-copy)
.\install-global.ps1 -Copy            # Copy fallback
.\install-global.ps1 -IncludeHooks    # Opt in to Node.js safety hooks
```

**macOS / Linux (Symlink):**
```bash
./install-global.sh                   # Link (zero-copy)
./install-global.sh --copy            # Copy fallback
./install-global.sh --include-hooks   # Opt in to Node.js safety hooks
```

---

## 4. Opt-In Safety Hooks (`extras/safety-hooks/`)

Requires **Node.js**. Stored outside the plugin root so `agy plugin validate --strict` passes with zero warnings.
- **Denies** raw `.env` / `.dev.vars` reads or dumps (allows templates and key-name-only extraction).
- **Prompts (`ask`)** on destructive Git commands (allowing `--force-with-lease`), destructive DB/filesystem commands (`DROP`, `TRUNCATE`, `migrate reset`, `rm -rf`, `Remove-Item -Recurse -Force`), and explicit new-package installs (allowing lockfile restores such as `npm install`, `npm ci`, `flutter pub get`, `pip install -r`).

If `~/.gemini/config/hooks.json` already exists, the installer refuses to overwrite it — merge the `dev-standards-safety-guard` entry manually and copy `safety-guard.mjs` beside `hooks.json`.

---

## 5. Validation

```bash
agy plugin validate --strict https://github.com/exa31/antigravity-dev-standards
```
