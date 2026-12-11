# agentic-dev-kit

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](./LICENSE)
[![Built for Antigravity](https://img.shields.io/badge/IDE-Google%20Antigravity-black.svg)](#compatibilité--standards-ouverts)
[![Open Standards](https://img.shields.io/badge/Standards-AGENTS.md%20%7C%20SKILL.md-green.svg)](#compatibilité--standards-ouverts)

Un système complet de **règles permanentes**, **13 Skills agentiques** et **garde-fous mécaniques** (Git hooks + CI + scan CVE) pour développer proprement avec des agents IA et transformer une app issue du *vibe coding* en un produit sécurisé, rapide et prêt pour la production.

---

## Pourquoi ce kit ?

Les prompts isolés ne suffisent pas : un agent finit toujours par oublier une consigne sur une longue session. **`agentic-dev-kit`** combine **3 couches complémentaires** :
1. **Règles permanentes (`AGENTS.md` + `rules/`)** : discipline d'exécution, conventions Git/PR, sécurité supply-chain & anti-injection, garde-fous applicatifs, Golden Stack et règles UI.
2. **Skills à la demande (`SKILL.md`)** : chargés uniquement quand tu les invoques (`/<nom>`), chacun imposant un cycle strict **Audit → Plan à valider → Implémentation → Walkthrough**.
3. **Garde-fous mécaniques (`lefthook.yml` + GitHub Actions + Dependabot)** : blocage automatique des secrets (`Gitleaks`), lint/format auto-détecté (`Biome` / `ESLint` / `Ruff`), Conventional Commits, scan CVE (`osv-scanner`) et actions CI épinglées par commit SHA.

---

## Architecture du repo

```text
agentic-dev-kit/
├── README.md
├── LICENSE
├── .gitignore
├── global-gemini/                        # Règles globales installées dans ~/.gemini/
│   ├── AGENTS.md                         # Gouvernance des dépendances & Golden Stack
│   └── config/
│       └── rules/
│           ├── agent-discipline.md       # Discipline d'exécution (always_on)
│           ├── git-github.md             # Branches, Conventional Commits, PR (always_on)
│           └── supply-chain-safety.md    # Sécurité extensions & anti-injection indirecte (always_on)
├── project-template/                     # Modèle déployé à la racine de chaque projet
│   ├── AGENTS.md                         # Carte d'identité du projet
│   ├── lefthook.yml                      # Hooks locaux auto-adaptatifs (Gitleaks, Biome/ESLint/Ruff, checks)
│   ├── docs/
│   │   └── DECISIONS.md                  # Journal des décisions techniques (ADR)
│   ├── .github/
│   │   ├── dependabot.yml                # Mises à jour hebdomadaires des GitHub Actions (+ stack)
│   │   └── workflows/
│   │       ├── ci.yml                    # CI GitHub Actions épinglée par SHA (Gitleaks + Lint/Typecheck/Test/Build)
│   │       └── security.yml              # Scan CVE hebdomadaire & PR via OSV-Scanner
│   └── .agents/
│       ├── rules/
│       │   ├── code-conventions.md       # Conventions code & typage (glob)
│       │   ├── security-guardrails.md    # Garde-fous sécurité permanents (always_on)
│       │   └── ui-rules.md               # Règles UI/accessibilité permanentes (glob)
│       └── skills/                       # 13 Skills invocables via /<nom>
│           ├── new-feature/SKILL.md
│           ├── debug-fix/SKILL.md
│           ├── ship-pr/SKILL.md
│           ├── audit-skill/SKILL.md
│           ├── 01-audit-arch/SKILL.md
│           ├── 02-audit-security/SKILL.md
│           ├── 03-audit-tests/SKILL.md
│           ├── 04-polish-ui/SKILL.md
│           ├── 05-polish-motion/SKILL.md
│           ├── 06-audit-perf/SKILL.md
│           ├── 07-audit-seo/SKILL.md
│           ├── 08-audit-cro/SKILL.md
│           └── 09-polish-mobile/SKILL.md
└── scripts/
    └── setup.sh                          # Installation globale, init projet et self-check
```

---

## Prérequis

- **Système** : macOS ou Linux (script compatible Bash 3.2+).
- **Outils recommandés** :
  - `git`
  - [`gitleaks`](https://github.com/gitleaks/gitleaks) — scan anti-fuites de secrets en pré-commit et en CI
  - [`lefthook`](https://github.com/evilmartians/lefthook) — exécution rapide des hooks Git locaux
  - `pnpm` — gestionnaire de paquets par défaut sur les projets JS/TS
  - [`osv-scanner`](https://github.com/google/osv-scanner) *(optionnel en local, exécuté en CI)* — scan déterministe de CVE sur les lockfiles

Sur macOS :

```bash
brew install gitleaks lefthook pnpm osv-scanner
```

---

## Démarrage rapide

### 1. Cloner le kit et vérifier son intégrité

```bash
git clone https://github.com/moussa-akabli/agentic-dev-kit.git
cd agentic-dev-kit
./scripts/setup.sh check
```

### 2. Installer les règles globales (une seule fois par machine)

Copie `global-gemini/AGENTS.md` et les 3 rules globales dans `~/.gemini/` (sauvegarde automatique de l'existant dans `~/.gemini/AGENTS.md.bak`) :

```bash
./scripts/setup.sh global
```

### 3. Initialiser un projet (nouveau ou existant)

Déploie les **3 rules** et **13 skills** dans `.agents/`, ainsi que `AGENTS.md`, `docs/DECISIONS.md`, `lefthook.yml`, `.github/dependabot.yml`, `.github/workflows/ci.yml` et `.github/workflows/security.yml` s'ils n'existent pas encore :

```bash
./scripts/setup.sh init /chemin/vers/ton-projet
```

Puis dans ton projet :
1. Personnalise `AGENTS.md` (stack, commandes exactes, architecture, zones sensibles), `docs/DECISIONS.md` et `.github/dependabot.yml` (décommente `npm` ou `pip` selon ta stack).
2. Si `git init` n'était pas encore fait lors de l'`init`, lance `lefthook install` dans le projet après `git init`.
3. Ouvre le projet dans Google Antigravity et tape `/skills` pour vérifier la détection des **13 Skills**.

---

## Catalogue des 13 Skills

Chaque Skill suit un cycle strict **Audit → Plan à valider → Implémentation → Walkthrough** (ou **Verdict** pour `/audit-skill`) avec point d'arrêt obligatoire avant toute écriture ou installation.

### Workflow quotidien & Sécurité extensions (4 Skills)

| Skill | Invocation | Usage principal |
| :--- | :--- | :--- |
| `new-feature` | `/new-feature` | Cadrer une nouvelle fonctionnalité (edge cases, sécurité, plan, tests, walkthrough) |
| `debug-fix` | `/debug-fix` | Résoudre un bug par analyse de cause racine et test de non-régression |
| `ship-pr` | `/ship-pr` | Contrôler le diff, lancer les checks, proposer des commits atomiques et une PR |
| `audit-skill` | `/audit-skill` | Auditer en lecture seule tout skill ou plugin tiers sur 8 vecteurs avant installation |

### Audits & Polish spécialisés (9 Skills)

| Skill | Invocation | Domaine couvert |
| :--- | :--- | :--- |
| `01-audit-arch` | `/01-audit-arch` | Code mort, dépendances inutilisées, fichiers géants, typage strict |
| `02-audit-security` | `/02-audit-security` | IDOR/BOLA, secrets, validation serveur, transactions, idempotence, rate limiting, CVE/lockfiles |
| `03-audit-tests` | `/03-audit-tests` | Filet de sécurité 80/20 (parcours critiques, anti-sur-mocking) |
| `04-polish-ui` | `/04-polish-ui` | 15 règles UI : typographie, contraste WCAG AA, grille 4pt, rayons concentriques, OKLCH |
| `05-polish-motion` | `/05-polish-motion` | Micro-interactions sobres GPU-only, interruptibles et `prefers-reduced-motion` |
| `06-audit-perf` | `/06-audit-perf` | Core Web Vitals (LCP, INP, CLS), bundle JS, polices, cascades réseau, mémoire |
| `07-audit-seo` | `/07-audit-seo` | SEO technique, OpenGraph/Twitter, `robots.txt`, `sitemap.xml`, JSON-LD & GEO (`noindex` sur le privé) |
| `08-audit-cro` | `/08-audit-cro` | Clarté landing, friction signup/pricing, onboarding/empty states, analytics privacy-friendly |
| `09-polish-mobile` | `/09-polish-mobile` | 10 règles mobiles (thumb zone, safe areas, clavier, cibles tactiles, haptics, Dynamic Type, listes 60/120fps) |

### Règles permanentes (6 Rules)

En complément des **13 Skills**, le kit applique **6 Rules** permanentes :
- **3 Rules globales** (`global-gemini/config/rules/`) : `agent-discipline.md` (`always_on`), `git-github.md` (`always_on`), `supply-chain-safety.md` (`always_on`).
- **3 Rules projet** (`project-template/.agents/rules/`) : `security-guardrails.md` (`always_on`), `code-conventions.md` (`glob`), `ui-rules.md` (`glob`).

---

## Garde-fous mécaniques

Les bonnes intentions ne suffisent pas ; trois couches automatiques bloquent les erreurs et failles supply-chain :

1. **Hooks Git locaux (`project-template/lefthook.yml`)** :
   - **`pre-commit`** (en parallèle) : blocage des secrets avec `gitleaks`, format/lint auto-détecté (`Biome`, `ESLint`, ou `Ruff` pour Python).
   - **`commit-msg`** : validation stricte du format **Conventional Commits** (`feat(scope): ...`).
   - **`pre-push`** : interdiction de pousser directement sur `main`/`master`, plus exécution auto-détectée de `typecheck` et `test`.
2. **CI GitHub Actions (`project-template/.github/workflows/ci.yml` & `security.yml`)** :
   - **`secrets-scan`** : exécution de `gitleaks/gitleaks-action` sur l'historique.
   - **`quality-and-build`** : `pnpm install --frozen-lockfile`, `lint`, `typecheck`, `test` et `build` sur chaque PR ou push vers `main`.
   - **`security.yml`** : scan CVE déterministe via `google/osv-scanner-action` sur PR et chaque lundi matin (conditionné à la présence d'un lockfile pour éviter les faux échecs sur repo neuf).
   - **Épinglage par commit SHA** : toutes les actions GitHub du kit sont épinglées sur leur SHA complet (compatibles Node 24) pour éviter les détournements de tags mutables.
3. **Dependabot (`project-template/.github/dependabot.yml`)** :
   - Maintient à jour chaque semaine les commit SHA des `github-actions` sans consommer de tokens IA (avec modèles prêts à décommenter pour `npm` et `pip`).

---

## Extensions officielles recommandées

À installer **à part** (sans les copier en dur dans ce repo pour profiter de leurs mises à jour continues) :

- **Google Chrome `modern-web-guidance`** *(plugin officiel Chrome / Edge / Firefox / MDN — 100 % hors-ligne)* : apporte les guides à jour sur les API navigateur modernes (`Popover API`, `View Transitions`, `Anchor Positioning`, Baseline) en complément de `/04-polish-ui`, `/05-polish-motion` et `/06-audit-perf` :
  ```bash
  npx modern-web-guidance@latest install
  # ou via Antigravity CLI :
  agy plugin install https://github.com/GoogleChrome/modern-web-guidance
  ```
- **Vercel `find-skills` (`skills.sh`)** *(option avancée uniquement)* : permet de rechercher des skills communautaires via `npx skills find`, **à n'utiliser qu'avec `/audit-skill` et la règle `supply-chain-safety.md` actifs** — ne jamais exécuter `npx skills add` sans inspection intégrale préalable des fichiers et validation explicite.

---

## Compatibilité & Standards ouverts

Ce kit repose sur des standards ouverts et fichiers Markdown lisibles par l'humain :
- **`AGENTS.md`** : contexte projet et gouvernance lisible par Google Antigravity, Gemini CLI, Codex CLI, Cursor, Claude Code, etc.
- **`SKILL.md` & `.agents/`** : format modulaire standardisé (frontmatter YAML + instructions) utilisé nativement par Google Antigravity.
- **Rules (`trigger: always_on` / `trigger: glob`)** : chargement permanent ou conditionné aux extensions de fichiers manipulées.

---

## MCP & /learn

- **Serveurs MCP recommandés** : associe ce kit à des serveurs MCP de confiance comme **Context7** (documentation à jour des frameworks), **Chrome DevTools MCP** (inspection DOM, console, réseau et Core Web Vitals) ou un MCP Git/GitHub pour les vérifications navigateur et PR.
- **Boucle `/learn`** : après un bug résolu avec `/debug-fix` ou une décision technique validée, utilise `/learn` (ou mets à jour `AGENTS.md` / `docs/DECISIONS.md`) pour transformer chaque piège récurrent en règle permanente.

---

## Maintenance

- **Mettre à jour `.agents/` sur un projet existant** : relance simplement `./scripts/setup.sh init /chemin/vers/ton-projet`. Les **3 rules** et **13 skills** sont mis à jour, tandis que tes fichiers personnalisés (`AGENTS.md`, `docs/DECISIONS.md`, `lefthook.yml`, `.github/dependabot.yml`, `.github/workflows/*.yml`) ne sont **jamais écrasés**.
- **Valider le kit après modification** : exécute `./scripts/setup.sh check` (vérifie la présence de tous les fichiers clés, les frontmatters des 6 Rules et 13 Skills, la correspondance `name:` ↔ dossier, ainsi que l'absence de dossiers parasites).

---

## Contribuer & Licence

Les contributions (corrections, améliorations de checklists, support de nouveaux linters/stacks dans `lefthook.yml` ou `ci.yml`) sont les bienvenues via Pull Request :
1. Crée une branche dédiée (`feat/...`, `fix/...`, `docs/...`).
2. Vérifie que `./scripts/setup.sh check` et la validation YAML passent avant d'ouvrir ta PR.

Distribué sous licence **MIT** — voir [LICENSE](./LICENSE).
*(Contenu du kit : **13 Skills** et **6 Rules**).*