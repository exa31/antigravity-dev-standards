---
name: observability-and-logging
description: >-
  Structured logging, request/correlation IDs, PII-safe redaction, health/ready
  endpoints, and actionable error telemetry. Use when adding logging, tracing,
  health checks, error reporting, or improving production debuggability. Don't
  use for quick local print debugging you intend to delete.
---

# Observability & Structured Logging

Make failures diagnosable in seconds from logs and health checks without leaking sensitive data or drowning in noise.

---

## 1. Structured Logging Rules

- **Emit structured JSON** in server/worker runtimes (not concatenated free-text strings) with consistent fields: `timestamp`, `level`, `msg`, `service`, `requestId`, and relevant entity IDs (`orderId`, `jobId`).
- **Propagate a correlation / request ID**: Generate a UUID if `X-Request-Id` is absent, attach it to logs, outbound service calls, and error responses so users can quote it in support tickets.
- **Use meaningful levels**:
  - `error`: unexpected failure requiring attention (include error name/code/stack).
  - `warn`: degraded state, retry triggered, fallback used, invalid config fallback.
  - `info`: high-value lifecycle events (boot, migration complete, job finished, state transition).
  - `debug`: verbose diagnostics disabled in production by default.

---

## 2. Privacy & Secret Redaction (Mandatory)

Never log:
- Passwords, API keys, JWTs, session cookies, `Authorization` headers, webhook secrets.
- Full payment card details, government IDs, or unnecessary personal data (PII).
- Raw multi-megabyte request/response bodies or uploaded file contents.

Apply centralized logger redaction (`redact: ['req.headers.authorization', '*.password', '*.token']`).

---

## 3. Health & Readiness Endpoints

- **Liveness (`/healthz`)**: Fast process check — confirms the server event loop responds (`200 OK`).
- **Readiness (`/readyz`)**: Verifies critical dependencies (DB ping, cache/queue connectivity) with a short timeout; returns `503` when unable to serve traffic safely.
- Never expose internal hostnames, versions, env keys, or raw exception stacks on unauthenticated health endpoints.

---

## 4. Error Handling & Noise Control

- Log each error **once at the boundary** that handles it — avoid logging and rethrowing at 4 layers (duplicate spam).
- Include actionable context (`operation`, `entityId`, `attempt`, `durationMs`) rather than generic `"Something went wrong"`.
- Remove temporary debug logs before finishing a task.
