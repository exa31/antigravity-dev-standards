---
name: async-jobs-and-webhooks
description: >-
  Reliable background queues, workers, scheduled jobs, retry/backoff policies,
  dead-letter queues, and webhook delivery/consumption mechanics. Use when
  building or debugging async jobs, workers, cron tasks, or webhook handlers.
  Don't use for vendor SDK adapter design or payment/OAuth contract setup
  (use third-party-integration).
---

# Async Jobs & Webhook Reliability

Design background jobs and webhooks assuming **at-least-once delivery**: duplicates, timeouts, crashes, and out-of-order events *will* happen.

---

## 1. Idempotent Consumers (Non-Negotiable)

- Deduplicate using a unique event/job key stored atomically in the DB (e.g., `INSERT ... ON CONFLICT (event_id) DO NOTHING`).
- Check current entity state inside a transaction before mutating (e.g., ignore `payment.succeeded` if order is already `paid`).
- Never assume an earlier event arrived first — handle out-of-order timestamps/versions gracefully.

---

## 2. Retries, Backoff & Dead-Letter Queues

- **Distinguish retryable vs permanent errors**: Retry timeouts, `429`, and `5xx`; fail immediately on invalid payloads (`400`/`422`) or missing referenced records.
- **Bounded exponential backoff + jitter**: Avoid tight infinite retry loops that stampede your DB or upstream APIs.
- **Dead-letter queue (DLQ)**: Move exhausted jobs to a DLQ with original payload, failure reason, and attempt count — and provide a safe way to inspect and replay.
- **Lease / visibility timeout**: Ensure processing timeouts exceed realistic job duration so two workers don't run the same job simultaneously.

---

## 3. Incoming Webhook Handler Pattern

1. **Read raw body** before JSON parsing when verifying HMAC signatures.
2. **Verify signature in constant time** (`crypto.timingSafeEqual`) plus timestamp tolerance (prevent replay attacks).
3. **Persist event & enqueue work fast**, then return `2xx` promptly — do not run slow PDF/email/image work synchronously inside the webhook HTTP request.
4. **Return `5xx` only when you want the sender to retry**.

---

## 4. Outgoing Webhook Delivery & Cron Safety

- Sign outbound payloads with HMAC + timestamp header so consumers can verify authenticity.
- Set strict per-delivery HTTP timeouts (e.g., `5–10s`) and record delivery attempt logs.
- Guard scheduled cron tasks against overlapping runs (distributed lock or atomic claim row) and be explicit about timezone (`UTC` vs local).
