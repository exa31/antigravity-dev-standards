# Universal Quick Diagnostics & Fast Verification Runbook

Running full production builds (`npm run build`, `flutter build apk`, `./gradlew assembleRelease`, `cargo build --release`) during routine debugging wastes minutes and floods context with logs.

This runbook provides a **universal stack-detection protocol** and a **fast zero-codegen diagnostic matrix** that adapts to whatever project is open.

---

## 1. Stack Auto-Detection Protocol

Identify the stack by checking root manifests first:

| Manifest File | Detected Stack | Primary Toolchain |
| :--- | :--- | :--- |
| `pubspec.yaml` | Flutter / Dart | `flutter`, `dart` |
| `build.gradle` / `settings.gradle` | Android / JVM | `./gradlew`, `android` CLI |
| `package.json` (`nuxt` in deps) | Nuxt (Vue) | `nuxi`, `vue-tsc`, `npm` |
| `package.json` (`next` in deps) | Next.js (React) | `next`, `tsc`, `npm` |
| `package.json` (TS / Worker) | Node.js / TypeScript / Cloudflare Workers | `tsc`, `tsx`, `wrangler` / `cf` |
| `pyproject.toml` / `requirements.txt` | Python | `python`, `ruff`, `mypy`, `pytest` |
| `go.mod` | Go | `go vet`, `go test` |
| `Cargo.toml` | Rust | `cargo check` |

---

## 2. Universal Rule: "Static Analysis First, Full Build Last"

> [!IMPORTANT]
> **Zero-codegen checks take 1–3 seconds; full production builds take 1–5 minutes.**
> Never trigger a full bundle or release build just to verify imports, types, or syntax.

| Stack | Fast Diagnostic (Seconds) | What to AVOID During Debugging |
| :--- | :--- | :--- |
| **Nuxt / Vue** | `npx vue-tsc --noEmit` or `npx nuxi typecheck` | Repeated `npm run build` |
| **Next.js / React** | `npx tsc --noEmit` | Repeated `npm run build` |
| **TypeScript / Workers** | `npx tsc --noEmit -p tsconfig.json` | Bundling with `tsup` / `webpack` just for type checks |
| **Flutter / Dart** | `flutter analyze` or `dart analyze` | Running `flutter build apk` to check syntax/types |
| **Android (Kotlin/Java)** | `./gradlew compileDebugSources` or `lint` | Running `./gradlew assembleRelease` |
| **Python** | `ruff check .` or `mypy .` | Running full E2E suites for a typo |
| **Go** | `go vet ./...` | Cross-compilation release builds |
| **Rust** | `cargo check` | Running `cargo build --release` |

---

## 3. MCP & Native Tool Shortcuts

Prefer integrated tools over raw shell commands when available:

- **Flutter / Dart**: Use `flutter_dart-mcp-server` tools (`analyze_files`, `get_runtime_errors`, `hot_reload`) instead of full rebuilds.
- **Android**: Use the `android` CLI and Device Hub/Compose Preview workflows when inspecting live devices or layouts.
- **Live Web / UI Debugging**: Delegate visual rendering checks, console flows, and DOM interactions to the **Browser Subagent** (`/browser`) instead of probing pages with `curl`.
- **Cloudflare Workers**: Use `cf dev` / `wrangler dev` local checks and inspect traces/logs rather than guessing production behavior.

---

## 4. Universal 4-Step Diagnostic Algorithm

```mermaid
flowchart TD
    Detect["1. Detect Stack via root manifest"] --> FastCheck["2. Run Fast Zero-Codegen Check"]
    FastCheck --> Result{"Passed?"}
    Result -- "Has Errors" --> FilterLog["3. Slice output to 25-30 lines"]
    FilterLog --> Pinpoint["Inspect exact file and line with read_file"]
    Pinpoint --> Fix["Surgical edit with edit_file"]
    Fix --> FastCheck
    Result -- Passed --> FinalCheck{"Full build explicitly requested?"}
    FinalCheck -- Yes --> FullBuild["4. Run production build with output limit"]
    FinalCheck -- No --> Done(["Complete turn cleanly"])
```

---

## 5. Stack-Specific Common Traps & Quick Fixes

### A. Web / SSR Frameworks (Nuxt, Next.js, SvelteKit)
- **`window is not defined` / `document is not defined`**: Browser DOM API ran during SSR. Guard with `import.meta.client` (Nuxt), `typeof window !== 'undefined'` (Next.js), or move into `onMounted()` / `useEffect()`.
- **`EADDRINUSE: address already in use :::3000`**:
  ```powershell
  Get-NetTCPConnection -LocalPort 3000 -ErrorAction SilentlyContinue | Select-Object -ExpandProperty OwningProcess -Unique
  Stop-Process -Id <PID> -Force
  ```

### B. Mobile & Desktop (Flutter, Dart, Android)
- **Type / Null Safety mismatch**: Run `dart analyze` to pinpoint the exact line.
- **Dependency / Gradle conflict**: Inspect `pubspec.yaml` / `pub get` or Gradle version catalog before editing native wrapper files.

### C. Backend & Workers (Node, Python, Workers)
- **Unhandled rejection / connection timeout**: Verify required `.env` / `.dev.vars` key names (never print live secret values!) before modifying DB pool logic.
- **ESM vs CJS mismatch**: Check `"type": "module"` in `package.json` when mixing `import`/`export` and `require()`.

---

## 6. Windows PowerShell 5.1 Output Limiting & Pitfalls

- Do **not** use `&&` or `||` — chain with `;` and check `$LASTEXITCODE` or `$?`.
- Always merge stderr (`2>&1`) when slicing build failures so errors aren't missed:

```powershell
# First 25 lines (typecheckers and linters)
<command> 2>&1 | Select-Object -First 25

# Last 30 lines (build failures where the summary is at the bottom)
<command> 2>&1 | Select-Object -Last 30
```
