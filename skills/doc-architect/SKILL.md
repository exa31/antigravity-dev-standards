---
name: doc-architect
description: >-
  Technical documentation architect for READMEs, ADRs, Mermaid diagrams, and
  CHANGELOGs. Use when creating or updating project documentation, architecture
  overviews, system workflow diagrams, technical decision records, or release
  notes. Don't use for inline code comments only or non-documentation refactors.
---

# Technical Documentation Architecture (Doc Architect)

This skill standardizes clear, accurate, scannable engineering documentation grounded directly in the actual repository.

---

## 1. Docs-as-Code Verification Rule

> [!IMPORTANT]
> **Never invent commands, ports, scripts, or environment variables.**
> Before writing or updating a README, ADR, or runbook, inspect the real source of truth (`package.json`, `pubspec.yaml`, `pyproject.toml`, `go.mod`, `Cargo.toml`, `.env.example`, CI files, or existing `docs/`).

### Conciseness Standard
- Cut marketing fluff and redundant prose.
- Make quickstart commands directly copy-pasteable.
- Put scripts, env vars, and prerequisites in scannable tables.

---

## 2. Professional README Anatomy

Include these sections in order (omit sections that genuinely don't apply):

1. **Title & Summary**: 1–2 sentences defining what the system does and who it serves.
2. **Key Capabilities**: Tight bullet list of core features.
3. **Architecture Overview**: Mermaid diagram showing components and data flow.
4. **Prerequisites**: Required runtimes/tools and minimum versions verified from manifests.
5. **Quickstart / Local Setup**: Exact commands verified against repo scripts:
   ```bash
   git clone <repo>
   cd <repo>
   cp .env.example .env
   npm install
   npm run dev
   ```
6. **Environment Variables**: Table of keys (from `.env.example` — never live `.env` values!), required/optional flag, and purpose.
7. **Available Scripts / Commands**: Table of verified commands (`dev`, `build`, `test`, `lint`, `migrate`).

---

## 3. Mermaid Diagram Standards & Syntax Safety

To prevent broken renders:
- **Quote labels with special characters**: Write `id["API Server (v2)"]` instead of `id[API Server (v2)]`.
- **Avoid HTML tags inside labels** (`<br>`, `<b>`, etc.).
- **Use supported diagram types only**: `flowchart TD` / `flowchart LR`, `sequenceDiagram`, `stateDiagram-v2`, `classDiagram`, `erDiagram`, `xychart-beta`.

### Architecture Flow Example
```mermaid
flowchart TD
    Client["Web / Mobile Client"] -->|HTTP / JSON| API["Backend API Server"]
    API -->|Read / Write| DB[("Primary Database")]
    API -->|Store Assets| Store[("Object Storage")]
    Worker["Background Worker"] -->|Poll / Process Jobs| DB
```

### Sequence Flow Example
```mermaid
sequenceDiagram
    autonumber
    actor User
    participant App as Frontend
    participant Server as API Server
    participant Store as Object Storage

    User->>App: Submit file
    App->>Server: POST /api/uploads
    Server->>Store: PutObject(bucket, key)
    Store-->>Server: 200 OK (object URL)
    Server-->>App: 200 JSON
    App-->>User: Render preview
```

---

## 4. Architecture Decision Record (ADR) Standard

Record significant architectural choices under `docs/adr/NNNN-short-title.md`:

```markdown
# ADR 001: Use S3-Compatible Object Storage for User Uploads

## Status
Accepted

## Context
User-uploaded media must survive container restarts and horizontal scaling. Storing files on local disk couples state to a single instance.

## Decision
Store uploads in an S3-compatible object storage service accessed via the standard S3 SDK, keeping local development swappable via environment configuration.

## Consequences
- **Positive**: Stateless app servers, standard API, easy provider portability.
- **Negative**: Adds an external storage service dependency and requires signed/CORS upload handling.
```

---

## 5. Changelog Standard (Keep a Changelog)

Group `CHANGELOG.md` entries by version using semantic tags:
- **`Added`** · **`Changed`** · **`Deprecated`** · **`Removed`** · **`Fixed`** · **`Security`**
