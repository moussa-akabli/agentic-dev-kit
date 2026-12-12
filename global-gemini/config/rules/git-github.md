---
trigger: always_on
description: Git branching, Conventional Commits, Pull Request, and destructive command safety rules.
---

# Git & GitHub Rules

- **Protect `main`**: Never work directly on `main` or `master`. Always create a dedicated branch (`feat/...`, `fix/...`, `refactor/...`, `chore/...`).
- **Atomic commits (Conventional Commits)**: Strictly follow `<type>(<scope>): <imperative summary>` (`feat`, `fix`, `refactor`, `perf`, `test`, `docs`, `chore`, `ci`). 1 commit = 1 clear logical intent.
- **Controlled staging**: Never run blind `git add .` or `git add -A`. Always inspect `git status` and `git diff --staged` to exclude `.env*`, keys, logs, and temporary files.
- **Strictly blocked without explicit approval**: `git commit`, `git push`, `git push --force`, `git reset --hard`, `git clean -fd`, deleting a remote branch, merging, or deploying to production.
- **Pull Requests**: Every PR must include Summary, Key Changes, Test Evidence (and before/after screenshots for UI changes), and Risks / Migrations if applicable.