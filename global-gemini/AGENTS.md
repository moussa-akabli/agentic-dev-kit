# Global Rules — Governance & Golden Stack

> Permanent execution, Git, and supply-chain rules are defined in `agent-discipline.md`, `git-github.md`, and `supply-chain-safety.md`.

## Dependency Governance
- Before installing a new package, verify that the native platform or an existing dependency is not already sufficient.
- Prefer only maintained, lightweight open-source libraries (MIT/Apache license).
- Never install any heavy dependency without explicit approval in the implementation plan.
- Never propose or initiate migrating existing tooling (e.g., switching ESLint to Biome or replacing an existing logger/ORM) when an equivalent is already configured in the repository.

## Open-Source Golden Stack *(strictly for greenfield projects or when no equivalent already exists)*
- **JS/TS Package Manager**: `pnpm` (default for new projects)
- **Validation & Env**: `zod` (JS/TS) / `pydantic` (Python)
- **UI & Icons**: `tailwindcss`, `shadcn/ui` (`radix-ui` / `base-ui`), `lucide-react`
- **Motion**: Pure CSS first; `motion` or `@formkit/auto-animate` only if needed
- **ORM / Database**: `drizzle-orm` or `prisma`
- **Authentication**: `better-auth` (or existing managed provider — never roll custom auth or crypto)
- **Quality & Testing**: `biome` (JS/TS), `ruff` (Python), `knip` (dead code), `vitest`, `playwright`, `pytest`
- **Logging**: `pino` (structured JSON without PII)