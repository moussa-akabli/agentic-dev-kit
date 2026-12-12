---
trigger: always_on
description: Always-on security, secrets protection, server-side validation, and access control guardrails.
---

# Always-On Security Guardrails

- **Zero secret leaks**: Never read, print, log, or commit `.env*`, private API keys, or tokens. Never put a secret into a client-exposed variable (`NEXT_PUBLIC_*`, `VITE_*`).
- **Mandatory server-side validation**: Every user input (`body`, `query`, `params`, uploads) received by an API route or Server Action must be schema-validated server-side (e.g., Zod / Pydantic) — never trust the frontend.
- **Anti-IDOR access control**: Every operation reading or mutating a private resource must verify both authentication AND ownership/role (`userId` / RLS).
- **Data & cost protection**:
  - Parameterized database queries only (anti-SQLi) and always paginated (`LIMIT`).
  - Verify the cryptographic signature of every incoming webhook (e.g., Stripe).
  - Set an explicit timeout on external HTTP calls and protect expensive endpoints (AI, emails, auth) with rate limiting.
- **Zero custom auth/crypto**: Always use standard authentication libraries and cryptographic primitives.