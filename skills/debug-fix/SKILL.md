---
name: debug-fix
description: Investigates and resolves bugs using strict root-cause analysis and regression testing. Use when the user reports a bug, crash, broken UI, failing test, or unexpected behavior.
---

# Skill: Root-Cause Bug Resolution

## Anti-Hack Rules
- **No blind guessing**: Never make speculative trial-and-error edits hoping something works.
- **Never hide a bug**: No silent `try/catch` blocks swallowing errors, no `as any`, and no disabling lint rules to mask a symptom.

## STEP 1 — REPRODUCTION & DIAGNOSIS
1. Gather the facts: exact error message, stack trace, network requests, database state, or behavior observed in the integrated browser (or via Playwright / local browser).
2. Trace the execution flow down to the **exact root cause** (exact file and line) and explain in 2–3 sentences *why* the bug happens.
3. If the fix touches more than 2 files, modifies a public API, or changes a DB migration, present your diagnosis + plan and wait for approval. Otherwise, proceed to Step 2.

## STEP 2 — TEST & MINIMAL FIX
1. If a test runner exists, first write a **failing regression test reproducing the bug**.
2. Apply the simplest, most targeted fix at the root cause (zero out-of-scope refactoring).
3. Verify that the new test passes, along with all project checks (`test`, `typecheck`, `lint`, `build`).
4. For UI/UX bugs, visually re-verify the scenario in the integrated browser (or via Playwright / local browser).

## STEP 3 — SUMMARY
Provide a concise **final walkthrough summary (Walkthrough Artifact if the IDE supports it)**:
- **Symptom** → **Root Cause** → **Applied Fix**
- **Evidence**: regression test result and/or browser verification screenshot
- If this error reveals a recurring project pitfall, propose in 1 line a rule to add via `/learn` (or add to `AGENTS.md` / `CLAUDE.md`).