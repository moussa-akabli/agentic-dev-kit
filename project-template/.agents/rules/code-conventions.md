---
trigger: glob
globs: "**/*.ts, **/*.tsx, **/*.js, **/*.jsx, **/*.py"
description: Code cleanliness, strict typing, error handling, and modularity conventions for source files.
---

# Code Conventions & Maintainability

- **Strict typing**: Avoid `any`, unsafe casts (`as any`), and unjustified `@ts-ignore`. Share types/schemas between frontend and backend.
- **Size & readability**: Keep functions short and components focused. If a file exceeds ~350 lines mixing UI, complex state, and network calls, split it cleanly.
- **Rule of 3**: Only extract a shared abstraction when the same business pattern genuinely appears in multiple places.
- **Explicit error handling**: Never leave empty or silent `catch` blocks; return clean errors without exposing stack traces or internal details to the client.
- **Hygiene**: Leave no debug `console.log`, unused imports, or dead commented-out code blocks.