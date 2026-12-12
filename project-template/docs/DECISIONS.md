# Architecture Decision Records (ADR)

This log tracks the project's structural technical choices. **The agent must read this file before any architecture change and never revert an active decision without explicit approval.**

---

## Entry Format
- **Date**: YYYY-MM-DD
- **Status**: `Active` | `Superseded by ADR-XXX`
- **Context**: Why this decision came up.
- **Decision**: What was chosen (and what was rejected).
- **Consequences**: Practical rules to follow in the codebase.

---

## ADR-001 — Initial tech stack *(template example — replace me)*
- **Date**: YYYY-MM-DD
- **Status**: `Template (replace at project kickoff)`
- **Context**: Choose a simple, strictly typed stack that is fast to maintain without over-engineering.
- **Decision**: [e.g., Next.js + Tailwind CSS + Drizzle ORM + Better Auth]. Rejected: microservices, Redux, custom auth.
- **Consequences**: Every new feature follows `AGENTS.md` conventions and uses the chosen ORM (no unparameterized raw SQL queries).