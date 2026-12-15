# Project Context — [PROJECT_NAME]

## 1. Product
- **Description**: [e.g., AI-assisted bookmark management SaaS]
- **App type**: [Public marketing site + Authenticated dashboard / Internal private tool]
- **Target users**: [e.g., Freelancers & SMBs, EN/FR]

## 2. Tech Stack
- **Framework**: [e.g., Next.js 16 (App Router) / Strict TypeScript]
- **Styling & UI**: [e.g., Tailwind CSS v4 + shadcn/ui, light & dark themes]
- **Database / ORM**: [e.g., PostgreSQL (Supabase) + Drizzle ORM]
- **Auth & Payments**: [e.g., Better Auth + Stripe]
- **Hosting**: [e.g., Vercel + Supabase]

## 3. Exact Commands
- Install: `pnpm install`
- Local dev: `pnpm dev`
- Production build: `pnpm build`
- Lint / Format: `pnpm lint`
- Typecheck: `pnpm typecheck`
- Unit/integration tests: `pnpm test`
- E2E tests: `pnpm test:e2e`
- DB migrations: `pnpm db:migrate`

## 4. Repository Architecture
- `src/app/` — Routes, pages, and API endpoints
- `src/components/ui/` — Generic UI components (design system)
- `src/features/` — Domain feature modules (UI + dedicated logic)
- `src/lib/` — Clients, helpers, validation, analytics
- `src/db/` — Database schema, migrations, queries
- `docs/DECISIONS.md` — Locked technical decisions (read before any architecture change)
- `docs/memory/STATE.md` — Working memory: current objective, blockers, next steps (cap: ~100 lines)
- `docs/memory/LESSONS.md` — Curated codebase pitfalls & permanent lessons learned
- `docs/sessions/` — Concise end-of-session reports created via `/wrap-up`

## 5. Required Environment Variables *(names only, never values)*
- See `.env.example` (`DATABASE_URL`, `AUTH_SECRET`, `NEXT_PUBLIC_APP_URL`, ...)

## 6. Project-Specific Rules & Sensitive Areas
- Never modify already-applied files in `src/db/migrations/`: create a new migration instead.
- Never modify billing logic (`src/lib/stripe.ts`) without explicit approval and tests.
- Always keep `docs/DECISIONS.md` up to date whenever a structural choice is confirmed.
- Never store secrets, tokens, or PII in `docs/memory/` or `docs/sessions/` (add `.obsidian/` and `AGENTS.local.md` to `.gitignore` if used locally).