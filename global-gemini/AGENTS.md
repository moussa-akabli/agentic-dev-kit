# Règles Globales — Gouvernance & Golden Stack

> Les règles permanentes d'exécution et de Git sont définies dans `config/rules/agent-discipline.md` et `config/rules/git-github.md`.

## Gouvernance des Dépendances
- Avant d'installer un nouveau paquet, vérifie que la plateforme native ou une dépendance déjà présente ne suffit pas.
- Privilégie uniquement des librairies open source maintenues (licence MIT/Apache) et légères.
- N'installe aucune nouvelle dépendance lourde sans mon accord dans l'*Implementation Plan*.

## Golden Stack Open Source *(à utiliser uniquement quand le besoin existe et si le projet n'a pas déjà d'équivalent)*
- **Gestionnaire JS/TS** : `pnpm` (par défaut sur les nouveaux projets)
- **Validation & Env** : `zod` (JS/TS) / `pydantic` (Python)
- **UI & Icônes** : `tailwindcss`, `shadcn/ui` (`radix-ui` / `base-ui`), `lucide-react`
- **Motion** : CSS pur d'abord ; `motion` ou `@formkit/auto-animate` seulement si nécessaire
- **ORM / BDD** : `drizzle-orm` ou `prisma`
- **Authentification** : `better-auth` (ou solution managée déjà en place — jamais d'auth/crypto maison)
- **Qualité & Tests** : `biome` (JS/TS), `ruff` (Python), `knip` (code mort), `vitest`, `playwright`, `pytest`
- **Logs** : `pino` (JSON structuré sans PII)