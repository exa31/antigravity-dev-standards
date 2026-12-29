# High-Efficiency Prompting & Collaboration Guide

How you prompt Antigravity directly dictates speed, cost, and accuracy. Following these patterns cuts iteration cycles sharply.

---

## 1. The Anatomy of a High-Velocity Prompt

A high-velocity prompt contains three components:
1. **Target**: Where the work should happen (file path, route, component, line number, or symbol).
2. **Context / Evidence**: Observed vs expected behavior (exact error line, input/output, screenshot).
3. **Constraint**: Boundaries (e.g., "don't change DB schema", "keep backward compatibility", "preserve existing design tokens").

### Comparison Example

#### ❌ Low-Efficiency Prompt
> *"Submitting the form fails, please fix it."*
>
> *Result*: The agent must search across the whole project, guess what was submitted, and spend multiple turns just locating the error.

#### ✅ High-Efficiency Prompt
> *"On the create-item form (`src/pages/items/new.tsx`), clicking Save returns 500 from `POST /api/items`. Log snippet: `null value in column title violates not-null constraint`. Add client-side form validation before submit without changing the DB schema."*
>
> *Result*: The agent jumps straight to the file and API handler, applies a surgical fix, and verifies it cleanly.

---

## 2. Leverage Built-in Context Features

1. **Active File & Cursor Tracking**: Antigravity sees your active tab and cursor line. You can say:
   > *"Fix the validation function in the file I currently have open."*
2. **Exact Paths / `@filename`**: Mentioning file paths skips exploratory searches.
3. **Browser & Visual Tasks**: For live web pages or UI checks, use **`/browser`** or describe the URL/flow directly instead of pasting giant HTML dumps. The Browser Subagent interacts with rendered pages and inspects visual state cleanly.

---

## 3. When to Use Slash Commands

| Command | When to Use | What It Does |
| :--- | :--- | :--- |
| **`/compact`** | Conversation is getting long | Compacts/summarizes context to free the context window without losing key facts. |
| **`/plan`** | Complex feature or risky refactor | Produces a step-by-step plan before making edits. |
| **`/goal`** | Multi-step autonomous work | Pushes execution thoroughly until the goal is fully achieved. |
| **`/grill-me`** | Ambiguous requirements or architecture | Interviews you to align on design decisions before writing code. |
| **`/learn`** | After fixing a tricky bug or setup quirk | Persists lessons/conventions for future sessions. |
| **`/boost`** | Hard coding or research tasks | Uses deeper thinking, strategic planning, and rigorous verification. |
| **`/teamwork`** | Large multi-part projects | Coordinates a team of autonomous agents working together. |
| **`/browser`** | Web browsing or live UI workflows | Drives a real browser for interactive testing and inspection. |
| **`/schedule`** | Reminders or recurring tasks | Sets a one-time timer or recurring cron automation. |

---

## 4. Context Hygiene & Efficient Iteration

- **Provide log snippets directly**: Paste the 5–15 relevant error lines from your terminal instead of asking the agent to re-run slow builds just to see the same error.
- **One task per conversation**: Start a fresh thread when switching to an unrelated topic, or run `/compact` if continuing a long thread.
- **Don't micromanage waiting**: Let background tasks run; Antigravity wakes up automatically when they finish.
- **Use any language naturally**: English, Indonesian, or mixed technical prose all work well — keep technical identifiers (*endpoint, payload, props, query, migration*) exact.
