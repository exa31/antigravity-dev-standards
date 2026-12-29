---
name: secret-and-config-safety
description: >-
  Secrets management, environment variable hygiene, AI-context leak prevention,
  client/server exposure boundaries, and incident response. Use when handling
  .env/.dev.vars files, config schemas, .gitignore baselines, credential
  audits, or deployment secrets. Don't use for non-sensitive application logic
  or general Git branching workflows.
---

# Secrets Management & Configuration Safety

This skill establishes strict rules for protecting credentials, preventing leaks into Git or AI conversation transcripts, and validating runtime configuration cleanly.

---

## 1. The Four Inviolable Laws of Secrets

1. **NEVER Commit Real Secrets**:
   Files containing real API keys, passwords, private keys, certificates, or tokens must never be tracked in Git.
2. **ALWAYS Synchronize `.env.example`**:
   Whenever a new environment variable is added, update `.env.example` immediately with safe placeholders and a short comment describing its purpose.
3. **FAIL-FAST at Startup**:
   Validate required configuration values at bootstrap. Throw a descriptive error listing missing/malformed variable names (never printing their values).
4. **NEVER Leak Live Secrets into AI Context or Logs**:
   Never run `read_file`, `cat`, `type`, or `Get-Content` on real `.env` or `.dev.vars` files. Secrets read into a tool output persist in the session transcript.
   - To check which keys exist in Windows PowerShell 5.1 (values stripped):
     ```powershell
     Get-Content .env | Where-Object { $_ -match '^\s*[A-Za-z_][A-Za-z0-9_]*=' } | ForEach-Object { ($_ -split '=', 2)[0].Trim() }
     ```
   - Otherwise inspect `.env.example` or config schema files instead.

---

## 2. Client vs Server Exposure Boundary

Anything shipped to a browser or mobile binary is **public**, even if stored in `.env`. Never put private keys, DB credentials, webhook secrets, or admin tokens behind client-bundled prefixes:

| Platform / Framework | Public (Exposed to Client Bundle) | Server-Only |
| :--- | :--- | :--- |
| **Vite** | `VITE_*` | Unprefixed server runtime vars |
| **Next.js** | `NEXT_PUBLIC_*` | Unprefixed (`process.env.*` in server code) |
| **Nuxt** | `NUXT_PUBLIC_*` | `runtimeConfig` (non-public keys) |
| **Astro / SvelteKit** | `PUBLIC_*` | Server env imports (`$env/static/private`) |
| **Flutter / Dart** | `--dart-define` / bundled assets | Backend proxy / server environment |

---

## 3. Fail-Fast Configuration Pattern

Validate environment configurations at boot without logging secret values:

```ts
import { z } from 'zod';

const envSchema = z.object({
  DATABASE_URL: z.string().url(),
  JWT_SECRET: z.string().min(32, 'JWT_SECRET must be at least 32 characters'),
  PORT: z.coerce.number().default(3000),
  NODE_ENV: z.enum(['development', 'production', 'test']).default('development'),
});

const parsed = envSchema.safeParse(process.env);
if (!parsed.success) {
  console.error('Invalid environment configuration:', parsed.error.flatten().fieldErrors);
  process.exit(1);
}

export const env = parsed.data;
```

### Multi-Runtime Notes
- **Local overrides**: Keep `.env.local` / `.env.<env>.local` untracked for developer-specific overrides.
- **Cloudflare Workers**: Store local dev secrets in `.dev.vars` (gitignored) and production secrets via `wrangler secret put` / `cf` secret commands — never in `wrangler.toml` / `wrangler.jsonc`.
- **CI / Containers**: Inject secrets via platform secret managers (GitHub Actions Secrets, Cloud Secret Manager), never bake them into Docker images or build layers.

---

## 4. Log Redaction & Masking Rules

Never log raw:
- Authorization headers (`Bearer eyJ...` → `Bearer [REDACTED]`)
- Database connection strings with passwords (`postgres://user:***@host/db`)
- Webhook signing secrets, session cookies, passwords, API keys, CVVs, private keys

```ts
export function maskSecret(secret?: string): string {
  if (!secret) return '';
  if (secret.length <= 8) return '********';
  return `${secret.slice(0, 3)}...${secret.slice(-3)}`;
}
```

---

## 5. Secret Leak Incident Response Protocol

Deleting a secret in a new commit does **not** remove it from Git history. If a real secret is ever committed or exposed:

1. **Rotate / Revoke Immediately**: Assume the secret is compromised the moment it leaves your machine or hits a push/log.
2. **Remove & Ignore**: Remove the secret from working tree files and ensure `.gitignore` covers the file pattern.
3. **Scrub History (if pushed)**: Rewrite history with `git filter-repo` or BFG Repo-Cleaner and coordinate a clean force-push with collaborators.
4. **Audit Usage**: Check provider audit logs for unexpected requests during the exposure window.

---

## 6. `.gitignore` Minimum Baseline

```gitignore
# Environment files
.env
.env.*
!.env.example
.dev.vars
.dev.vars.*
!.dev.vars.example

# Credentials & Keys
*.pem
*.key
*.p12
*.p8
*.jks
*.keystore
id_rsa*

# Service Account files
*service-account*.json
*credentials*.json

# OS & Editor files
.DS_Store
Thumbs.db
```
