---
name: 03-audit-tests
description: Designs and implements a pragmatic 80/20 test safety net covering the app's most critical user paths (auth, permissions, core CRUD, payments, E2E smoke tests). Use when adding regression tests. Do not use for fixing a single isolated bug (use debug-fix instead).
---

# Mission: Building a Test Safety Net (Critical Path Coverage)

Identify the most critical paths of this application and establish a reliable, targeted test suite to prevent silent regressions during future changes.

## Strict Rules & Guardrails
- **Pragmatism (80/20 rule)**: Do NOT chase 100% code coverage. Do not write brittle tests on CSS details or trivial functions. Focus strictly on what would hurt if it broke in production.
- **Honest tests (Anti-over-mocking)**: Never mock the logic you are testing. Mock only external boundaries (Stripe, LLM APIs, email/SMS delivery).
- **Data safety**: Tests must NEVER touch a production database, or trigger real payments or outbound emails.
- **Existing tooling first**: Use the test framework already installed in the project (`vitest`, `jest`, `pytest`, `playwright`, etc.). If none is installed, propose a lightweight choice in the plan and wait for approval before installing.
- **Git safety**: Never commit or push without explicit approval.

---

## STEP 0 — RISK AUDIT & TEST PLAN (DO NOT MODIFY ANY FILE)

Inspect the codebase and produce a **structured implementation plan (Implementation Plan Artifact if the IDE supports it)** containing:
1. **Current test status**: Installed tools, existing tests (and whether they pass or fail).
2. **Map of the 5 to 10 most critical paths** (depending on the app: authentication, access control / anti-IDOR protection, core CRUD business flow, payments/webhooks/quotas, critical calculations).
3. **Proposed lightweight strategy**:
   - **Unit tests**: Only on pure, critical business logic (calculations, validations, permissions, parsers).
   - **Integration tests**: On key API endpoints / Server Actions (happy path + invalid inputs `400` + unauthorized access `401/403`).
   - **E2E tests (Smoke / Happy Paths)**: 2 to 4 complete user journeys in the browser if an E2E tool is appropriate.

**MANDATORY STOP GATE**: Wait for plan approval before installing anything or writing tests.

---

## EXECUTION & FINAL VERIFICATION
1. Implement the approved tests deterministically (zero flaky/random tests, no arbitrary `sleep` calls).
2. If a test reveals a real existing bug in business code, **do not work around it in the test**: fix the bug or clearly flag it.
3. Actually run the entire test suite (and verify build + lint + typecheck pass).
4. Produce a **final walkthrough summary (Walkthrough Artifact if the IDE supports it)** containing: list of covered paths, actual test execution results, any bugs discovered, and the exact command to run before each deployment.
