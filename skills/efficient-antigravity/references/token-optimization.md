# Token & Context Optimization Guide

Context saturation is the primary cause of attention degradation, hallucinations, slow turn latency, and high token costs. Follow these technical rules to keep conversations lean and fast.

---

## 1. The Cost of Context Bloat

Every turn re-sends the accumulated conversation context:
- **Attention degradation**: Earlier constraints and edge cases are easier to miss in bloated threads.
- **Latency & cost scaling**: Large tool outputs stay in context and compound across every subsequent turn.
- **Avoidable round-trips**: Making 5 sequential single-tool turns costs far more than 1 turn with 5 batched calls.

---

## 2. Parallel Tool Batching

Always batch independent calls in the same turn:
- Issue all independent `read_file` calls together.
- Run unrelated read-only checks together in one shell command separated by `;`.
- Edit multiple independent files in the same turn.
- Do not split search → read → read → read across four turns when the file paths are already known.

---

## 3. Reading Code & Media Conservatively

### Anti-Pattern: Full-File Dumps
```json
// BAD: Reading an entire 800-line file to inspect one method
{
  "Path": "d:/workspace/app/src/services/user.service.ts"
}
```

### Best Practice: Targeted Slices
```json
// GOOD: Pinpointing the method and reading only its bounds
{
  "Path": "d:/workspace/app/src/services/user.service.ts",
  "StartLine": 45,
  "EndLine": 85
}
```

### Workflow for Finding Code
1. Search with `rg` (if installed) or `Select-String` via `run_command`, filtering by extension/path.
2. Read the exact matching line range with `read_file`, adding ~20–30 lines of padding above and below.
3. For PDFs, images, spreadsheets, audio, or video, use `read_file` with targeted options (`StartPage`/`EndPage`, `VisibleCells`, `StartTime`/`EndTime`) rather than converting to giant text dumps.

---

## 4. Terminal Output Throttling (Windows PowerShell 5.1)

Antigravity on Windows runs **Windows PowerShell 5.1** (not PowerShell 7+/pwsh and not bash):
- Do **not** use `&&` or `||` — chain with `;` and check `$LASTEXITCODE` or `$?`.
- Do **not** assume POSIX flags (`head -n`, `tail -n`, `grep`, `rm -rf`). Use PowerShell cmdlets.

### Best Practices:
```powershell
# Capture first 30 lines (great for typecheckers and linters)
npx tsc --noEmit 2>&1 | Select-Object -First 30

# Capture last 40 lines (great for build failures where errors appear at the end)
npm run build 2>&1 | Select-Object -Last 40

# Check exit code explicitly after a command
go test ./... 2>&1 | Select-Object -Last 30; "EXIT=$LASTEXITCODE"
```

Use quiet flags (`--silent`, `--quiet`, `--no-progress`, `--no-color`) whenever supported.

---

## 5. Surgical Editing vs Full Rewrites

| Operation | Tool to Use | Why |
| :--- | :--- | :--- |
| Changing one block or function | `edit_file` (`Target` / `Replacement`) | Minimal token consumption, clean diff |
| Modifying multiple sections in one file | `edit_file` (`Edits` array) | Single-pass edit, preserves untouched lines |
| Creating a brand new file | `write_file` | Appropriate for new modules only |
| Rewriting an existing 500-line file | **AVOID** | Wastes thousands of tokens and risks unintended regressions |

---

## 6. Context Recovery & Isolation

- **Compact long threads**: Recommend `/compact` when a conversation grows long but still needs continuity.
- **Start fresh on unrelated tasks**: Don't carry a 50-turn debugging transcript into a new feature.
- **Isolate noisy exploration**: Delegate broad codebase surveys to the `research` subagent (or parallel fan-outs to `run_workflow`) so raw search results don't pollute your main context.
- **Use progressive disclosure**: Keep `SKILL.md` and `GEMINI.md`/`AGENTS.md` concise; store bulky manuals in `references/`.
- **Clean up scratch files**: Place one-off scripts and temporary outputs in `<appDataDir>/brain/<conversation-id>/scratch/`.
