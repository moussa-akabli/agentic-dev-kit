---
name: bootstrap-project
description: Scans an existing or newly initialized repository to automatically populate AGENTS.md and ADR-001 in docs/DECISIONS.md with accurate stack, commands, architecture, and environment variable names. Use right after setup.sh init or when AGENTS.md still contains template placeholders. Do not use for refactoring application code.
---

# Skill: Project Context Bootstrap (`AGENTS.md` & `ADR-001`)

## Objective
Eliminate unfilled template placeholders (`[PROJECT_NAME]`, `[e.g., ...]`) by inspecting the actual codebase and generating an accurate, concise `AGENTS.md` and initial `docs/DECISIONS.md` entry.

## Strict Guardrails
- **Never read secret values**: Inspect `.env.example` / `.env.sample` only (variable names, never `.env` values).
- **Facts only**: Every command, framework version, and directory listed must come directly from repository files (`package.json`, `pyproject.toml`, `go.mod`, `Cargo.toml`, CI workflows, etc.).
- **Keep it concise**: `AGENTS.md` should stay focused (~40–70 lines) so it does not bloat every agent session.

---

## STEP 0 — REPOSITORY INSPECTION & DRAFT (DO NOT MODIFY ANY FILE)
1. Inspect top-level directory structure and manifests (`package.json`, `pnpm-lock.yaml`, `pyproject.toml`, `uv.lock`, `go.mod`, `Cargo.toml`, `Makefile`, `Dockerfile`, `.github/workflows/*`, `.env.example`).
2. Identify:
   - Exact product/repo name and apparent app type.
   - Exact tech stack (framework, language, UI, DB/ORM, auth, test runner, linter).
   - Exact verified commands (`install`, `dev`, `build`, `lint`, `typecheck`, `test`, `test:e2e`, `db:migrate`).
   - Top-level source directories and their responsibilities.
   - Sensitive areas (migrations, auth, billing/payments, webhooks, security rules).
3. Present the drafted `AGENTS.md` and updated `ADR-001` in `docs/DECISIONS.md` (highlighting any unknowns the user should clarify).

**MANDATORY STOP GATE**: Wait for explicit approval before overwriting `AGENTS.md` or `docs/DECISIONS.md`.

---

## STEP 1 — APPLY & VERIFY
1. Write the approved `AGENTS.md` and `docs/DECISIONS.md`.
2. Confirm zero `[PROJECT_NAME]` or `[e.g.,` placeholders remain.
3. Optionally suggest updating `docs/memory/STATE.md` with the current milestone.
