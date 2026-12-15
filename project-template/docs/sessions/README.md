---
type: session-index
tags:
  - memory
  - sessions
---

# Session Reports (`docs/sessions/`)

Each completed coding session produces a short, structured report via `/wrap-up`:

- **Filename**: `YYYY-MM-DD-<short-slug>.md` (e.g., `2026-04-15-stripe-webhook-idempotency.md`)
- **Length cap**: ~50 lines max (signal over verbosity)
- **Privacy & security**: Never include `.env` values, tokens, API keys, or user PII.
- **Distillation flow**:
  1. Write the session report here.
  2. Update [[STATE]] with current status and next steps.
  3. Propose durable architecture choices for [[DECISIONS]] and recurring pitfalls for [[LESSONS]].

## Team vs. Local Hygiene
- **Committed & shared**: `AGENTS.md`, `docs/DECISIONS.md`, `docs/memory/LESSONS.md`, and (for solo/small teams) `docs/memory/STATE.md` + `docs/sessions/`.
- **Keep local (`.gitignore`)**: `.obsidian/` (if you open `docs/` as an Obsidian Vault) and `AGENTS.local.md` (personal machine preferences).

## Report Template

```markdown
---
type: session-report
date: YYYY-MM-DD
branch: feat/example
tags: [session]
---

# Session — <Short Title>

## Done
- Bullet summary of changes + key files touched

## Errors & Root Causes
- Symptom -> Root cause -> Fix (or `None`)

## Decisions & Lessons
- Promoted to [[DECISIONS]]: `None` / `ADR-XXX`
- Promoted to [[LESSONS]]: `None` / short summary

## Verification
- Commands run (`lint`, `typecheck`, `test`, `build`) and result

## Next Steps
- Exact handoff synced to [[STATE]]
```
