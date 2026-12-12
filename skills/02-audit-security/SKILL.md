---
name: 02-audit-security
description: Performs a pre-production security, data integrity, cost-protection, and backend reliability audit tailored for vibe-coded apps (IDOR, secrets, server validation, transactions, idempotency, rate limiting, DB indexing). Use before deploying to production. Do not use for visual UI changes.
---

# Mission: Pre-Production Audit (Security, Reliability & Performance — Vibe Coding Edition)

Audit this codebase prior to production deployment to detect and fix security vulnerabilities, data-integrity bugs, unbounded cost leaks, and critical bottlenecks.

## Strict Rules & Guardrails
- **Anti-over-engineering (YAGNI rule)**: Tailor recommendations strictly to the current scale and stack of the project. **Never add disproportionate hyperscale architecture** (no microservices, Sharding, CQRS, Event Sourcing, Saga, Kafka, Service Discovery, or heavy new infra components). Favor simple, idiomatic, maintainable fixes.
- **Do not break any functionality**: Preserve all expected user-facing behaviors.
- **Code vs. Infra separation**: If an item belongs to the hosting provider or managed database (e.g., automated backups, TLS, Reverse Proxy, WAF, external Connection Pooler), do not hack it in application code — list it under an "Infrastructure Actions" section.
- **Git safety**: Never run `git commit`, `git push`, or deploy without explicit approval.

---

## STEP 0 — FULL AUDIT & PRIORITIZED PLAN (DO NOT MODIFY ANY FILE)

Inspect the entire project (frontend, backend/API, database schema, middlewares, config, dependencies) and produce a **structured implementation plan (Implementation Plan Artifact if the IDE supports it)** ranking all identified issues by severity:
- **P0 — Blocker (Security / Data loss / Unbounded costs)**
- **P1 — High (Reliability / Real performance / Observability)**
- **P2 — Useful improvement (Production hygiene)**

For each detected issue, state:
1. **Category & Severity** (`P0` / `P1` / `P2`)
2. **Exact file(s) and line(s)**
3. **Concrete risk** (exploit or outage scenario in 1 sentence)
4. **Proposed simple fix** (or `Infrastructure Action`)

**MANDATORY STOP GATE**: Wait for explicit approval of the plan before modifying any code.

---

## AUDIT CHECKLIST TO INSPECT THOROUGHLY

### 1. Security & Access Control (Priority P0)
- **Authentication & Authorization (IDOR / BOLA)**: Verify that every API endpoint / Server Action / DB query validates both the session AND resource ownership (`userId` / role / RLS policies).
- **Secrets & Sensitive Data**: Search for any private key, token, or secret exposed client-side (`NEXT_PUBLIC_`, `VITE_`, JS bundle) or hardcoded. Verify API responses do not leak sensitive fields (password hashes, tokens, unnecessary PII).
- **Server-Side Validation**: All user inputs (`body`, `query`, `params`, uploads) must be validated and typed server-side (e.g., Zod / Pydantic) — never trust the frontend.
- **Classic Vulnerabilities**: SQL/NoSQL injection, XSS (`dangerouslySetInnerHTML`, unsanitized HTML rendering), SSRF, overly permissive CORS (`*` with credentials), webhook signature verification (e.g., Stripe), size/MIME type limits on uploads.
- **Headers & Cookies**: Session cookies (`HttpOnly`, `Secure`, `SameSite`) and baseline security headers.

### 2. Data Integrity & Reliability (Priority P0/P1)
- **Database Transactions**: Verify that critical multi-step operations (payments, credits, linked multi-table writes) use atomic transactions.
- **Idempotency & Race Conditions**: Identify actions vulnerable to double-clicks, duplicate requests, or replayed webhooks (payments, quota/inventory deductions, unique creations) and secure them (idempotency keys, DB unique constraints, conditional atomic updates).
- **Resilient External Calls**: Add explicit **timeouts** on third-party HTTP/API calls and **retries with exponential backoff** only on safe/idempotent operations (without blocking the user indefinitely).
- **Clean Error Handling**: No silent crashes, no stack traces or raw SQL errors returned to the client, and proper Error Boundaries / clean error pages.

### 3. Performance, Cost & Pragmatic Scalability (Priority P1)
- **Rate Limiting & Cost Protection**: Verify rate limiting on sensitive routes (login, signup, password reset, contact) and especially on expensive endpoints (AI/LLM calls, email/SMS sending, file generation).
- **Database**: Spot **N+1** queries, filtered/joined/sorted columns missing **Database Indexing**, missing **pagination / `LIMIT`** on lists, and check **Connection Pooling** handling (critical in serverless environments).
- **Pragmatic Caching**: Only propose caching (HTTP headers or lightweight cache) on clearly identified slow or expensive reads, with a simple invalidation rule.

### 4. Supply Chain, Lockfiles & Active CVEs (Priority P0/P1)
- **Committed Lockfile Required**: Verify that an up-to-date lockfile (`pnpm-lock.yaml`, `package-lock.json`, `uv.lock`, `poetry.lock`, `go.sum`, `Cargo.lock`) is checked into version control (without a lockfile, scanners return false negatives).
- **Deterministic Dependency Scan**: Run `osv-scanner -r ./` (or fall back to `pnpm audit` / `pip-audit`) to inspect direct and transitive dependencies against official CVE databases.
- **Recent Advisories & Reachability**: Supplement with targeted web checks on recent official advisories (GHSA / NVD) for critical frameworks and packages in the repo (Next.js, React, Auth, ORM, FastAPI...), then check whether the vulnerable function is actually called (*reachability*) before proposing a targeted upgrade.
- **GitHub Actions & Extensions**: Verify commit-SHA pinning in critical CI workflows and tracking via `.github/dependabot.yml`.

### 5. Production Readiness & Observability (Priority P1/P2)
- **Environment Variables**: Fail-fast validation of required env vars at startup + up-to-date `.env.example`.
- **Observability**: Clean structured logs without leaking secrets/PII, removal of sensitive debug `console.log` statements, `/health` endpoint if relevant, and a clean hook for error tracking (e.g., Sentry).
- **Backups / Disaster Recovery**: Remind in the "Infrastructure Actions" section to verify automated DB backups and API/cloud spending limits.

---

## FINAL VERIFICATION
After approval and applying fixes:
1. Run build, typecheck, linter, and existing tests (and add/update unit or integration tests covering the fixed P0 vulnerabilities if a test runner is available).
2. Produce a **final walkthrough summary (Walkthrough Artifact if the IDE supports it)** containing:
   - Table of `P0 / P1 / P2` issues (`Fixed` / `Deferred` / `N/A`)
   - List of modified files
   - Short checklist of **Manual Infrastructure Actions** (DB backups, API spending caps, production env vars, DNS/TLS).
