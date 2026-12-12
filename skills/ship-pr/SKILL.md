---
name: ship-pr
description: Prepares clean atomic Conventional Commits and a Pull Request description after running full pre-commit quality and security checks. Use when the user wants to commit, push, or open a PR.
---

# Skill: Clean Commit & Pull Request Preparation

## Absolute Guardrail
NEVER run `git commit`, `git push`, or create a PR without first displaying the summary below and obtaining explicit approval.

## STEP 1 — GIT CHECK & DIFF HYGIENE
1. Check the active branch (`git branch --show-current`). If currently on `main` or `master`, propose a dedicated branch name (`feat/...`, `fix/...`, `refactor/...`) first.
2. Inspect `git status` and the full `git diff` to detect and flag:
   - Any sensitive or stray files (`.env*`, keys, dumps, temporary screenshots, logs).
   - Any forgotten debug `console.log`, dead commented-out code, or out-of-scope changes.

## STEP 2 — QUALITY CHECKS
1. Run the verification commands defined in `AGENTS.md` (`lint`, `typecheck`, `test`, `build`).
2. If `gitleaks` is available locally, run a scan on the changes (`gitleaks git --pre-commit --redact --staged --verbose` or on the working tree).
3. **If any check fails**, stop immediately and offer to fix it before any commit.

## STEP 3 — COMMIT(S) & PR PROPOSAL (WAIT FOR APPROVAL)
Present for approval:
1. **Staging & atomic commits plan** (Conventional Commits format):
   - Exact list of files to stage (never blind `git add .`).
   - Proposed commit message(s) (e.g., `feat(auth): add zod validation on signup`).
2. **Ready-to-publish Pull Request draft**:
   - **Summary** (what and why in 2–3 points)
   - **Key changes** (impacted files/modules)
   - **How to test / Evidence** (commands run + before/after screenshots if UI)
   - **Risks / Migrations / Env vars** (`None` or explicit list)

**MANDATORY STOP GATE**: Only execute Git/GitHub commands after explicit confirmation.