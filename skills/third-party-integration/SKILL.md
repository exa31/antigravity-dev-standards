---
name: third-party-integration
description: >-
  Safe integration patterns for external vendor APIs (payment gateways, SMS,
  WhatsApp, email, OAuth, maps) including thin adapters, timeouts, secret
  isolation, and realistic sandbox/callback simulation. Use when integrating or
  testing third-party services. Don't use for internal queue/worker mechanics
  (use async-jobs-and-webhooks).
---

# Third-Party Service Integrations

Isolate vendor quirks behind a clean adapter, fail predictably when external APIs degrade, and verify using official sandboxes or realistic payload simulations.

---

## 1. Thin Adapter Boundary

- Wrap each external vendor inside one dedicated module/service (e.g., `services/payments/stripe.adapter.ts`) exposing domain-friendly methods (`createCheckout`, `verifyCallback`).
- Map vendor-specific payloads and status codes to internal domain enums at the boundary — never leak raw vendor shapes across controllers or UI.
- Never swap or add vendor SDKs without checking existing installed dependencies and asking the user first.

---

## 2. Resilience & Timeouts

- **Always set explicit HTTP timeouts** (e.g., `5–15s`) — never rely on unbounded default sockets that hang workers.
- **Safe retries only**: Retry idempotent reads or mutations carrying an idempotency key on `429`/`5xx`/network timeout with bounded backoff; never blindly retry unkeyed charges or SMS sends.
- **Handle partial failure explicitly**: When your DB updates before a vendor call fails (or vice versa), record a recoverable status (`pending_confirmation` / `failed`) instead of silently reporting success.

---

## 3. Secrets & Environment Hygiene

- Keep vendor API keys, OAuth secrets, and webhook signing secrets strictly server-side (never client-bundled prefixes like `VITE_*` / `NEXT_PUBLIC_*`).
- Document required vendor keys and sandbox flags in `.env.example` (never read live `.env` values into context).

---

## 4. Testing Without Hollow Mocks

- **Prefer official vendor sandbox / test mode** first (Stripe test keys, Midtrans sandbox, Mailpit/sandbox SMTP).
- When live/sandbox calls are impossible locally, build a **realistic local callback/webhook simulation** matching real headers, HMAC signature verification, payload fields, and status transitions (`pending` → `paid` / `failed` / `expired` / duplicate callback).
- Always disclose clearly in verification reports which external vendor call used a sandbox or local simulation.
