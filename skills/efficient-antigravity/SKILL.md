---
name: efficient-antigravity
description: >-
  Standard operating procedures for maximizing speed, token economy, and
  execution accuracy with Google Antigravity. Use when optimizing agent
  workflows, minimizing context usage, running fast targeted diagnostics,
  setting up project rules/skills/hooks, or improving Antigravity
  collaboration. Don't use for general programming questions unrelated to
  Antigravity workflows or agent efficiency.
---

# Efficient Antigravity: Operational Standard

This skill establishes workflows and technical protocols to make pairing with Google Antigravity fast, precise, and token-efficient. It eliminates common agent anti-patterns (context bloat, sequential round-trips, trial-and-error guessing, polling, and full-file dumps) and leverages native Antigravity capabilities.

---

## 1. Core Directives for Efficiency

| Pillar | Principle | Anti-Pattern to Avoid | Correct Workflow |
| :--- | :--- | :--- | :--- |
| **Token Economy** | Minimal context footprint | Dumping 800+ lines with `read_file` | Search for line numbers (`rg` / `Select-String` via `run_command`) → read ±30 lines with `read_file` (`StartLine`/`EndLine`) |
| **Parallel Batching** | Fewer turns = lower cost | Calling 1 read/search tool per turn | Batch every independent read, search, edit, or check in a single turn |
| **Surgical Editing** | Targeted diffs | Rewriting entire existing files via `write_file` | Use `edit_file` (`Target`/`Replacement` or `Edits` array for multi-block changes) |
| **Reactive Execution** | Event-driven waiting | Polling `manage_task status` or shell `sleep` loops | Run commands async with `NotificationTimeoutSeconds` or `IsDaemon: true`; wait for automatic wakeup |
| **Zero-Guess Diagnostics** | Evidence-first action | Random edits hoping errors disappear | Read exact stack trace → inspect failing line → apply minimal fix → run fast static check |
| **Continuous Learning** | Persist repo knowledge | Repeating the same mistake across sessions | Use `/learn` or capture conventions in `GEMINI.md` / `AGENTS.md` |

---

## 2. Fast Tool Selection Matrix

```mermaid
flowchart TD
    Task(["Incoming Task"]) --> Web{"Live web page or UI interaction?"}
    Web -- Yes --> Browser["browser subagent (delegate directly)"]
    Web -- No --> Broad{"Broad survey or fan-out over many files?"}
    Broad -- "Single survey" --> Research["invoke_subagent (research)"]
    Broad -- "Many independent slices" --> Workflow["run_workflow (parallel Python orchestration)"]
    Broad -- No --> Search{"Need to locate code?"}
    Search -- Yes --> RunSearch["run_command (rg / Select-String)"]
    Search -- No --> Read{"Need to read text or media?"}
    Read -- Yes --> ReadFile["read_file (StartLine/EndLine for text; native PDF/image/audio/video)"]
    Read -- No --> Edit{"Modifying an existing file?"}
    Edit -- "Single or multi-block" --> EditFile["edit_file (Target/Replacement or Edits)"]
    Edit -- "Brand new file" --> WriteFile["write_file"]
    Edit -- No --> Cmd{"Running shell command?"}
    Cmd -- "Fast command" --> RunSync["run_command (WaitMsBeforeAsync 5000-10000)"]
    Cmd -- "Dev server / watcher" --> RunDaemon["run_command (IsDaemon=true)"]
```

---

## 3. Power-User Slash Commands

Recommend these slash commands when they remove friction:

- **`/compact`**: Compact or summarize long conversations to free context window before attention degrades.
- **`/plan`**: Step-by-step planning before implementing complex or high-risk changes.
- **`/goal`**: Multi-step autonomous execution that should not stop prematurely until the definition of done is met.
- **`/grill-me`**: Interactive interview to lock down requirements and design decisions before writing code.
- **`/learn`**: Persist a non-obvious fix, setup quirk, or project convention into customizations so it is not repeated.
- **`/boost`**: Deep thinking, strategic planning, multiple perspectives, and rigorous verification for complex projects.
- **`/teamwork`**: Coordinate a team of autonomous agents on large multi-part projects.
- **`/browser`**: Drive live web browsing, visual inspection, and web app interactions.
- **`/schedule`**: Set one-time timers or recurring background automations.

---

## 4. Execution Lifecycle

### Phase 1: Pinpoint & Isolate
1. **Never read whole large files blindly.** If an error mentions `server/utils/image.ts:42`, call `read_file` with `StartLine: 20` and `EndLine: 65`.
2. **Batch independent lookups.** Issue all needed `read_file` and search calls in one turn.
3. **Filter terminal output.** Never let verbose commands dump thousands of lines into context. On **Windows PowerShell 5.1**, chain dependent steps carefully (`;`, checking `$LASTEXITCODE` — never `&&` or `||`) and slice output with `Select-Object -First 30` or `Select-Object -Last 30`.

### Phase 2: Surgical Action
1. Craft the smallest possible patch that resolves the root cause.
2. Use `edit_file` with exact whitespace context; group multiple non-overlapping edits to the same file into a single `Edits` array.
3. Keep scratch scripts inside `<appDataDir>/brain/<conversation-id>/scratch/`, not the repository root.

### Phase 3: Fast Verification
1. Run targeted static checks first (e.g., `npx tsc --noEmit`, `dart analyze`, `cargo check`) before slow full builds.
2. Wait reactively for background tasks to finish — never poll or `sleep`.

---

## 5. Antigravity Customization Architecture

Choose the right layer instead of cramming everything into one file:

- **Rules (`GEMINI.md` / `AGENTS.md`)**: Always-on guidelines scoped hierarchically to a directory. Keep them concise (per-file cap: **24 KB**; shared global/always-on rules budget: **20,000 tokens**).
- **Skills (`skills/<name>/SKILL.md`)**: Progressive disclosure runbooks. Only `name` and `description` are loaded initially; full instructions load on demand. Put bulky details in `references/`.
- **Hooks (`hooks.json`)**: Deterministic lifecycle guardrails (e.g., `PreToolUse` blocking reads of `.env` or prompting on `git push --force`) — more reliable than prose rules alone.
- **Plugins (`plugins/<name>/plugin.json`)**: Bundle related skills, `rules/AGENTS.md`, `hooks.json` (at plugin root), and `mcp_config.json` into one shareable unit.

---

## 6. Detailed Reference Sub-documents

- [Token & Context Optimization Guide](references/token-optimization.md) - Parallel batching, targeted reads, PowerShell 5.1 log throttling, and `/compact`.
- [Prompting & User Collaboration Guide](references/prompting-guide.md) - High-velocity prompts, slash commands, browser tasks, and context hygiene.
- [Quick Diagnostics & Build Runbook](references/quick-diagnostics.md) - Fast zero-codegen checks, MCP shortcuts, and PowerShell 5.1 tips across stacks.
- [Global Setup Guide](references/global-setup.md) - Syncing skills globally, plugin packaging, and opt-in safety hooks.
