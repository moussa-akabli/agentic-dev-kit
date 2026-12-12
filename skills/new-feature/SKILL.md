---
name: new-feature
description: Plans, specifies, implements, and tests a new product feature safely. Use when the user asks to add a new feature, screen, API endpoint, or user flow. Do not use for bug fixes or pure refactoring.
---

# Skill: Clean Feature Development

## Objective
Avoid "blind vibe coding" by clearly scoping requirements, edge cases, and security before writing a single line of code.

## STEP 0 — MINI-SPEC & PLAN (DO NOT MODIFY ANY FILE)
1. Read `AGENTS.md`, `docs/DECISIONS.md` (if present), and existing files related to the target area.
2. Produce a concise **structured implementation plan (Implementation Plan Artifact if the IDE supports it)** containing:
   - **Goal & expected behavior** (user journey in 3–5 bullet points).
   - **Edge cases**: empty states, loading, network/server errors, unauthorized access, duplicates.
   - **Data / API / Security impact**: schema/migration if any, server-side input validation, access control (auth + ownership/role).
   - **Files to create / modify** (maximize reuse of existing UI components and design tokens).
   - **Test plan**: which test(s) will prove the feature works.

**MANDATORY STOP GATE**: Wait for plan approval before coding.

## STEP 1 — INCREMENTAL IMPLEMENTATION
1. Implement the data/validation/API layer first, then the UI while strictly following the existing design system (tokens, 4pt grid, `:focus-visible` states, responsive layout).
2. Introduce zero new dependencies that were not approved in the plan.
3. Add at least one targeted test covering the critical logic or newly created endpoint (if a test runner is present).

## STEP 2 — VERIFICATION & DELIVERABLE
1. Run `lint`, `typecheck`, `test`, and `build`.
2. Test the full journey in the integrated browser (or via Playwright / local browser) (desktop + mobile if UI) and confirm zero console errors.
3. Produce a **final walkthrough summary (Walkthrough Artifact if the IDE supports it)** detailing: what was implemented, files created/modified, test/screenshot evidence, and any follow-up items.