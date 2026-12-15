---
name: resume
description: Performs a fast, read-only cold-start briefing at the beginning of a coding session by inspecting AGENTS.md, docs/DECISIONS.md, docs/memory/STATE.md, recent git history, and the latest session report. Use when starting or resuming work on a project. Do not use to modify code.
---

# Skill: Cold-Start Session Resume

## Objective
Restore full situational awareness in seconds at the start of a new conversation or after switching coding agents, without loading unnecessary files into context.

## Strict Guardrails
- **Strict read-only mode**: Never edit files, run migrations, or modify Git state during `/resume`.
- **Minimal context**: Read only the targeted memory/context files below — do not scan the entire repository.

---

## STEP 1 — INSPECT PROJECT MEMORY & GIT STATE
1. Read `AGENTS.md` (if present) for exact commands and sensitive areas.
2. Read `docs/memory/STATE.md` (if present) for current objective, blockers, and next steps.
3. Read `docs/DECISIONS.md` and `docs/memory/LESSONS.md` (if present) to surface active constraints and known pitfalls.
4. Check the most recent file in `docs/sessions/` (if any) for the latest handoff context.
5. Run read-only Git checks: `git branch --show-current`, `git status -s`, and `git log -n 5 --oneline`.

---

## STEP 2 — DELIVER 5-POINT BRIEFING
Output a concise briefing (under 25 lines) with:
1. **Current branch & working tree**: Clean or uncommitted changes summary.
2. **Active objective**: What is currently in progress (from `STATE.md` / latest session).
3. **Key constraints & pitfalls**: Top 2–3 relevant rules from `DECISIONS.md` / `LESSONS.md`.
4. **Blockers / open items**: Anything pending or failing.
5. **Recommended next action**: The exact first concrete step, then ask the user to confirm how to proceed.
