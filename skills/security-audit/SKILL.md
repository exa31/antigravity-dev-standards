---
name: security-audit
description: >-
  Practical application security audit covering OWASP risks: broken access
  control (IDOR), injection, XSS/CSRF/CORS, file upload safety, mass
  assignment, rate limiting, and auth hardening. Use when reviewing endpoints,
  auth flows, uploads, user input handling, or before shipping sensitive
  features. Don't use for pure visual styling or static copy edits.
---

# Practical Security Audit (OWASP Focus)

Audit changed code paths from an attacker's perspective. Prioritize real, exploitable flaws over theoretical noise.

---

## 1. High-Priority Vulnerability Checklist

### Access Control & AuthZ (Most Common Critical Bug)
- **IDOR / BOLA**: Every endpoint taking a resource ID (`:id`, `orderId`, `fileId`) verifies the authenticated user owns it or has role permission — never trust client-supplied `userId` or `tenantId`.
- **Fail closed**: Default deny when role/session is missing, expired, or invalid.
- **Function-level auth**: Admin/internal endpoints enforce server-side role checks, not just hidden UI buttons.

### Injection & Unsafe Execution
- **SQL / NoSQL**: Use parameterized queries or query builders exclusively — zero string interpolation of user input.
- **Command / Path Injection**: Never pass user input into shell strings (`exec`, `spawn` with `shell: true`); sanitize filenames and verify resolved paths stay inside allowed directories (prevent `../` traversal).
- **SSRF**: For user-supplied URLs fetched server-side, allowlist protocols (`https:`), block loopback/private IP ranges (`127.0.0.1`, `169.254.169.254`, `10.0.0.0/8`), and disable unsafe redirects.

### Web & API Hardening
- **XSS**: Escape untrusted HTML; avoid `dangerouslySetInnerHTML` / `v-html` unless sanitized with an allowlist sanitizer (e.g., DOMPurify).
- **CSRF & Cookies**: Set `HttpOnly`, `Secure`, and `SameSite=Lax/Strict` on session cookies; verify origin/CSRF token on cookie-authenticated mutations.
- **CORS**: Never combine `Access-Control-Allow-Origin: *` with `Access-Control-Allow-Credentials: true`; allowlist explicit trusted origins.
- **Mass Assignment**: Pick/validate explicit request fields instead of spreading raw `req.body` directly into DB updates/inserts.
- **Rate Limiting**: Protect login, OTP, password reset, search, and expensive endpoints from brute force and abuse.

### File Uploads
- Enforce max file size on the server (not just client).
- Validate both extension **and** magic bytes/content type against a strict allowlist.
- Store with generated UUID filenames outside executable web roots; serve untrusted downloads with safe `Content-Disposition` / `X-Content-Type-Options: nosniff`.

---

## 2. Audit Reporting Format

Report findings sorted by severity (`Critical`, `High`, `Medium`, `Low`):
- **Location**: clickable file/line reference
- **Exploit scenario**: concise 1–2 sentence attack path
- **Fix**: minimal, concrete remediation
- **Verification**: how to confirm the fix closes the exploit path (real unauthorized request test)
