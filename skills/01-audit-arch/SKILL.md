---
name: 01-audit-arch
description: Audits codebase architecture to remove dead code and unused dependencies, split oversized files, clarify boundaries, and tighten types without changing behavior. Use for post-vibe-coding cleanup or refactoring audits. Do not use for new features or UI redesign.
---

# Mission: Architecture Audit & Pragmatic Cleanup (Post-Vibe Coding)

Audit the structure of this codebase to eliminate technical debt accumulated during rapid development (dead code, oversized files, duplication, weak typing) and make the project clean and easy to evolve.

## Strict Rules & Guardrails
- **Zero functional changes**: This is pure refactoring. No user-facing behavior, route, API contract, or visual style may be altered.
- **Anti-over-engineering (YAGNI rule)**: Do not rewrite the project into hexagonal Clean Architecture, do not create unnecessary abstractions or factories, do not switch frameworks, and do not move files merely for aesthetic preference.
- **Rule of 3**: Only extract duplicated logic into a shared helper/component if it genuinely appears in multiple places with the same business intent.
- **Git safety**: Work locally only; never run `git commit` or `git push` without explicit approval.

---

## STEP 0 — ARCHITECTURE AUDIT & PLAN (DO NOT MODIFY ANY FILE)

Inspect the entire repository and produce a **structured implementation plan (Implementation Plan Artifact if the IDE supports it)** listing precisely:
1. **Dead code & unused dependencies**: Orphaned files/components/exports, forgotten debug routes, obsolete commented-out code blocks, unused packages in `package.json` (or equivalent).
2. **"God" files (God Components / Services)**: Files exceeding ~350–400 lines that mix UI, complex state management, network calls, and business logic, with a simple splitting proposal.
3. **Blurred boundaries & duplications**: Hardcoded DB/API calls scattered inside UI components, copy-pasted business logic, redundant helpers.
4. **Typing & contracts**: Excessive use of `any`, unjustified `@ts-ignore` / `@ts-expect-error`, duplicated or out-of-sync types between frontend and backend.
5. **Risk per refactoring**: Classify each action (`Low risk` / `Medium risk`) and list impacted files.

**MANDATORY STOP GATE**: Present this plan and wait for explicit approval before editing code.

---

## EXECUTION & FINAL VERIFICATION
1. Apply the approved cleanups step by step (dead code first, then typing, then splitting oversized files).
2. Verify that the **build**, **typecheck**, **linter**, and **existing tests** pass with zero errors and no new warnings.
3. Visually verify the main screens in the integrated browser (or via Playwright / local browser) to confirm zero regressions.
4. Produce a **final walkthrough summary (Walkthrough Artifact if the IDE supports it)** detailing: removed code/dependencies, split files, typing improvements, and modified files.
