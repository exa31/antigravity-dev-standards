---
name: git-workflow
description: >-
  Standardized Git workflow covering Conventional Commits, branch naming,
  atomic staging, destructive-command safety, secret leak checks, and PR
  documentation. Use when staging, committing, branching, reviewing diffs,
  pushing, or opening Pull Requests. Don't use for non-Git file edits or
  runtime debugging.
---

# Git Workflow & Version Control Standard

This skill enforces clean commit history, safe Git operations, branch hygiene, and accidental-leak prevention across any repository.

---

## 1. Conventional Commits Specification

Follow [Conventional Commits v1.0.0](https://www.conventionalcommits.org/):

```text
<type>(<optional scope>): <short imperative description>

[optional body explaining WHY, not just WHAT]

[optional footer(s): Closes #123, BREAKING CHANGE: ...]
```

| Type | Purpose | Example |
| :--- | :--- | :--- |
| **`feat`** | New user-facing or system feature | `feat(auth): add oauth2 login flow` |
| **`fix`** | Bug fix | `fix(upload): reject empty files before storage write` |
| **`refactor`** | Code restructuring without behavior change | `refactor(db): extract shared client pool helper` |
| **`perf`** | Performance improvement | `perf(images): serve resized webp thumbnails` |
| **`chore`** | Maintenance, deps, tooling, config | `chore(deps): upgrade typescript to latest minor` |
| **`docs`** | Documentation only | `docs(readme): add local setup steps` |
| **`test`** | Adding or fixing tests | `test(parser): cover malformed input edge cases` |
| **`style`** | Formatting / whitespace only | `style(ui): normalize tailwind class order` |
| **`ci`** | CI/CD pipeline changes | `ci(actions): run typecheck on pull requests` |

**Summary Line Rules**: lowercase type and description; imperative present tense (`add`, not `added`); no trailing period; keep under 72 characters.

---

## 2. Destructive Git Safety Rules

> [!CAUTION]
> **NEVER** run destructive or history-rewriting commands without **explicit user approval**:
> - `git push --force` / `git push -f`
> - `git reset --hard`
> - `git checkout -- .` / `git restore .` (discards uncommitted work)
> - `git clean -fd`
> - `git commit --no-verify` (bypasses safety/lint hooks)

- When force-pushing a rebased feature branch is explicitly requested, prefer **`git push --force-with-lease`** (never raw `--force`, and never on `main`/`master`).
- If a local reset/branch deletion goes wrong, check **`git reflog`** before taking further action.

---

## 3. Branch Hygiene & Integration

- **Branch naming**: `<type>/<short-kebab-slug>` — e.g., `feat/user-invitations`, `fix/null-avatar-crash`, `chore/upgrade-sdk`, `docs/api-quickstart`.
- **Integration strategy**:
  - **Squash and merge** feature branches with noisy WIP commits to keep `main` linear and readable.
  - **Merge commit / Rebase** when individual atomic commits carry clear historical value.

---

## 4. Atomic Staging Protocol

> [!IMPORTANT]
> **One Commit = One Logical Unit of Work.** Do not bundle unrelated refactors, bugfixes, and dependency bumps in a single commit.

1. Run `git status` to inspect modified, deleted, and untracked files.
2. Stage explicitly by file or hunk (`git add <file>` or `git add -p`); avoid blind `git add .` when untracked temp files or env files exist.
3. Inspect what will be committed:
   ```powershell
   git diff --staged --stat
   ```

---

## 5. Pre-Commit Secret Scanner Checklist

Verify none of the following files or token patterns are staged (enforce automatically via a Git pre-commit hook or an Antigravity `PreToolUse` hook where possible):

- [ ] Secret/env files: `.env`, `.env.local`, `.env.production`, `.dev.vars`, `*.pem`, `*.key`, `*.p12`, `*.p8`, `*.jks`, `*.keystore`, `*service-account*.json`, `*credentials*.json`
- [ ] Token / credential patterns: `sk-proj-`, `sk-ant-`, `AIza`, `ghp_`, `gho_`, `github_pat_`, `xoxb-`, `AKIA`, `sb_secret_`, or DB URIs with inline passwords (`postgres://user:pass@`)
- [ ] Build/cache artifacts: `node_modules/`, `dist/`, `.output/`, `.nuxt/`, `.next/`, `build/`

If a secret file is accidentally staged, unstage immediately:
```powershell
git restore --staged <file>
```

---

## 6. Pull Request (PR) Template

```markdown
## Summary of Changes
- Concise bullet points of what changed.

## Motivation & Context
- Why this change is needed (link issue/ticket if applicable).

## Verification & Testing
- [x] Static typecheck / lint passed.
- [x] Relevant automated tests passed.
- [x] Verified manually (UI / CLI / API).

## Checklist
- [x] No secrets, temporary files, or stray debug logs committed.
- [x] Docs / `.env.example` updated (if applicable).
```
