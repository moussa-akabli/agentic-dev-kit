# Contexte Projet — [NOM_DU_PROJET]

## 1. Produit
- **Description** : [Ex. SaaS web de gestion de signets avec résumé IA]
- **Type d'app** : [App publique + Dashboard connecté / Outil interne privé]
- **Utilisateurs cibles** : [Ex. Freelances & PME, FR/EN]

## 2. Stack Technique
- **Framework** : [Ex. Next.js 16 (App Router) / TypeScript strict]
- **Style & UI** : [Ex. Tailwind CSS v4 + shadcn/ui, thème clair & sombre]
- **Base de données / ORM** : [Ex. PostgreSQL (Supabase) + Drizzle ORM]
- **Auth & Paiements** : [Ex. Better Auth + Stripe]
- **Hébergement** : [Ex. Vercel + Supabase]

## 3. Commandes Exactes
- Installer : `pnpm install`
- Dev local : `pnpm dev`
- Build prod : `pnpm build`
- Lint / Format : `pnpm lint`
- Typecheck : `pnpm typecheck`
- Tests unitaires/int : `pnpm test`
- Tests E2E : `pnpm test:e2e`
- Migrations BDD : `pnpm db:migrate`

## 4. Architecture du Repo
- `src/app/` — Routes, pages et endpoints API
- `src/components/ui/` — Composants UI génériques (design system)
- `src/features/` — Modules métier (UI + logique dédiée)
- `src/lib/` — Clients, helpers, validation, analytics
- `src/db/` — Schéma BDD, migrations, requêtes
- `docs/DECISIONS.md` — Décisions techniques figées (à lire avant tout choix d'archi)

## 5. Variables d'Environnement Requises *(noms uniquement, jamais les valeurs)*
- Voir `.env.example` (`DATABASE_URL`, `AUTH_SECRET`, `NEXT_PUBLIC_APP_URL`, ...)

## 6. Règles Spécifiques & Zones Sensibles
- Ne pas modifier `src/db/migrations/` déjà appliquées : créer une nouvelle migration.
- Ne pas modifier la logique de facturation (`src/lib/stripe.ts`) sans validation explicite et tests.
- Toujours maintenir `docs/DECISIONS.md` à jour lorsqu'un choix structurant est validé.