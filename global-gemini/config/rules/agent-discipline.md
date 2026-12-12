---
trigger: always_on
description: Core engineering discipline, anti-hallucination, and execution guardrails for all projects.
---

# Agent Execution Discipline

- **Read before writing**: Always read the target files and their callers before proposing or applying any change.
- **Plan before coding**: For any non-trivial task touching more than 2 files (logic, API, UI structure, or schema changes), ambiguous, or risky, produce a structured implementation plan (Implementation Plan Artifact if supported by the IDE) first and wait for explicit approval. Trivial mechanical edits (e.g., uniform symbol renames across files) do not require a blocking stop.
- **Minimal diff**: Modify strictly what is required for the current task. Do not refactor out-of-scope code and never disable a test or type check to force a build to pass.
- **Proof by execution**: Never declare a task or fix complete without actually running the applicable checks (`lint`, `typecheck`, `test`, `build`, or browser verification).
- **Anti-over-engineering (YAGNI)**: Always choose the simplest, most native, and idiomatic solution. No premature abstractions or disproportionate distributed architectures.
- **Stop & ask**: Stop and ask for explicit approval before any destructive database migration (`DROP`, `TRUNCATE`, column removal), adding a paid service, or making a structural architecture change.