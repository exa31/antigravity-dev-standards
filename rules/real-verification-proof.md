---
trigger: always_on
description: >-
  Prove every feature, fix, endpoint, query, or UI flow under real runtime
  conditions without mocking your own code or database.
---

# Real Verification Proof (Anti-Mock)

- **No real proof, not done**: Static reading and typechecks alone are not proof. After any runnable feature, fix, endpoint, DB query, or UI change, execute the actual flow and show real observed results — even if the repo has no automated test suite. Clean up temporary test data afterwards.
- **Never mock your own code**: Do not stub your own API routes, services, business logic, auth middleware, or database just to make tests pass. Run against the real local server, real dev/test database, and live rendered UI (`/browser`).
- **External-only exception**: Simulation is allowed *only* for external third-party systems unsafe or costly to call live in dev (e.g., live payment gateways, paid SMS/WhatsApp). Use the official sandbox first, or a realistic local webhook/callback simulation matching real payloads & status transitions — never a hollow `return true` stub. Disclose any simulation clearly.
- **Report concisely**: Exact endpoint/command/UI flow executed + real observed output (HTTP status, key payload/DB state, or live UI & reload behavior).
