[English](./README.md) | **Français**

# agentic-dev-kit

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](./LICENSE)
[![Multi-Harness](https://img.shields.io/badge/Agents-Antigravity%20%7C%20Claude%20%7C%20Codex%20%7C%20Cursor%20%7C%20Copilot%20%7C%20OpenCode%20%7C%20ZCode-black.svg)](#compatibilité-multi-harness)
[![Open Standards](https://img.shields.io/badge/Standards-AGENTS.md%20%7C%20SKILL.md-green.svg)](#compatibilité-multi-harness)

![agentic-dev-kit — Vibe Coding vers la Production](./docs/assets/hero-banner.jpg)

Un système complet de **6 règles permanentes**, **17 Skills agentiques**, **mémoire projet compatible Obsidian** et **garde-fous mécaniques** (hooks Git multi-stack + hooks runtime optionnels + CI épinglée par SHA + scan CVE) pour développer proprement avec des agents IA et transformer une app issue du *vibe coding* en un produit sécurisé, rapide et prêt pour la production.

---

## Pourquoi ce kit ?

Les prompts isolés ne suffisent pas : un agent finit toujours par oublier une consigne sur une longue session. **`agentic-dev-kit`** combine **3 couches complémentaires** à partir d'une **source unique de vérité** :

1. **Règles permanentes (`AGENTS.md` + 6 `rules/`)** : discipline d'exécution (protocole *cold-start*, coupe-circuit anti-boucle après 3 échecs, vérification factuelle), conventions Git/PR, sécurité supply-chain & anti-injection indirecte, garde-fous applicatifs, Golden Stack et règles UI — avec un budget de mots contrôlé en CI contre le *context rot*.
2. **Skills à la demande (`skills/*/SKILL.md`) & Mémoire compatible Obsidian (`docs/memory/`, `docs/sessions/`)** : chargés uniquement quand tu les invoques (`/<nom>`), combinant un cycle strict **Audit → Plan à valider → Implémentation → Récapitulatif**, une continuité inter-sessions (`/resume`, `/wrap-up`), l'auto-configuration du projet (`/bootstrap-project`) et la revue adversariale (`/review-pr`).
3. **Garde-fous mécaniques (`lefthook.yml` + Hooks Runtime + GitHub Actions + Dependabot)** : blocage automatique des secrets (`Gitleaks`), lint/typecheck/test auto-détecté multi-stack (`Biome`, `ESLint`, `Ruff`, `mypy`/`pytest`, `go`, `cargo`), garde-fou runtime `PreToolUse` optionnel (`--with-hooks`), Conventional Commits, scan CVE (`osv-scanner`) et actions CI épinglées par commit SHA.

---

## Compatibilité Multi-Harness

Construit sur des standards ouverts (`AGENTS.md` + `skills/*/SKILL.md`) sans aucune duplication de fichiers. Un seul script `setup.sh` synchronise ton projet et génère les ponts natifs pour chaque agent :

![Architecture 3 couches & Compatibilité Multi-Harness](./docs/assets/architecture-overview.jpg)

| Agent de Code / Harness | `AGENTS.md` | Dossier Skills | Dossier Rules | Commande d'installation |
| :--- | :--- | :--- | :--- | :--- |
| **Google Antigravity** | `AGENTS.md` + `~/.gemini/AGENTS.md` | `.agents/skills/` | `.agents/rules/` + `~/.gemini/config/rules/` | `--target standard` + `global` |
| **Claude Code** | `CLAUDE.md` (`@AGENTS.md`) | `.claude/skills/` *(symlink → `../.agents/skills`)* | `.claude/rules/*.md` (`paths:`) + `~/.claude/rules/` | `--target claude` + `global --claude` |
| **OpenAI Codex CLI** | `AGENTS.md` | `.agents/skills/` | `.agents/rules/` | `--target standard` ou `npx skills add` |
| **OpenCode** | `AGENTS.md` | `.agents/skills/` | `.agents/rules/` | `--target standard` ou `npx skills add` |
| **Cursor** | `AGENTS.md` | `.agents/skills/` | `.cursor/rules/*.mdc` (`alwaysApply` / `globs`) | `--target cursor` |
| **GitHub Copilot** | `AGENTS.md` | `.agents/skills/` | `.agents/rules/` | `--target standard` ou `npx skills add` |
| **Z.ai / ZCode** | `AGENTS.md` | `.agents/skills/` | `.agents/rules/` | `--target standard` ou `npx skills add` |

---

## Architecture du repo

```text
agentic-dev-kit/
├── README.md                             # Documentation principale en anglais
├── README.fr.md                          # Documentation en français
├── LICENSE
├── .gitignore
├── docs/
│   └── assets/                           # Visuels README & intro vidéo promo
│       ├── hero-banner.jpg
│       ├── architecture-overview.jpg
│       └── intro-bumper.mp4
├── .github/                              # Auto-CI du kit (tests E2E macOS Bash 3.2 + Ubuntu)
│   ├── dependabot.yml
│   └── workflows/
│       └── ci.yml
├── skills/                               # Source canonique unique des 17 Skills (compatible npx skills)
│   ├── bootstrap-project/SKILL.md        # Auto-remplissage AGENTS.md & ADR-001
│   ├── resume/SKILL.md                   # Brief de reprise à froid (lecture seule)
│   ├── wrap-up/SKILL.md                  # Mini-rapport de fin de session & distillation mémoire
│   ├── new-feature/SKILL.md
│   ├── debug-fix/SKILL.md
│   ├── review-pr/SKILL.md                # Revue de code/PR adversariale (lecture seule)
│   ├── ship-pr/SKILL.md
│   ├── audit-skill/SKILL.md
│   ├── 01-audit-arch/SKILL.md
│   ├── 02-audit-security/SKILL.md
│   ├── 03-audit-tests/SKILL.md
│   ├── 04-polish-ui/SKILL.md
│   ├── 05-polish-motion/SKILL.md
│   ├── 06-audit-perf/SKILL.md
│   ├── 07-audit-seo/SKILL.md
│   ├── 08-audit-cro/SKILL.md
│   └── 09-polish-mobile/SKILL.md
├── global-gemini/                        # Gouvernance globale & 3 rules permanentes
│   ├── AGENTS.md                         # Gouvernance des dépendances & Golden Stack
│   └── config/
│       └── rules/
│           ├── agent-discipline.md       # Discipline d'exécution, cold-start & circuit breaker (always_on)
│           ├── git-github.md             # Branches, Conventional Commits, PR (always_on)
│           └── supply-chain-safety.md    # Sécurité extensions & anti-injection indirecte (always_on)
├── project-template/                     # Modèle déployé à la racine de chaque projet
│   ├── AGENTS.md                         # Carte d'identité du projet
│   ├── lefthook.yml                      # Hooks locaux multi-stack (JS/TS, Python, Go, Rust)
│   ├── docs/
│   │   ├── DECISIONS.md                  # Journal des décisions techniques (ADR)
│   │   ├── memory/
│   │   │   ├── STATE.md                  # Mémoire de travail compatible Obsidian (plafond ~100 lignes)
│   │   │   └── LESSONS.md                # Pièges du codebase & apprentissages durables
│   │   └── sessions/
│   │       └── README.md                 # Convention & modèle des rapports de fin de session
│   ├── .github/
│   │   ├── dependabot.yml                # Mises à jour hebdomadaires des GitHub Actions (+ stack)
│   │   └── workflows/
│   │       ├── ci.yml                    # CI GitHub Actions épinglée par SHA (Gitleaks + Lint/Typecheck/Test/Build + Postgres)
│   │       └── security.yml              # Scan CVE hebdomadaire & PR via OSV-Scanner
│   ├── .claude/
│   │   └── settings.hooks.example.json   # Modèle optionnel de hook PreToolUse pour Claude Code
│   └── .agents/
│       ├── hooks/
│       │   └── pre-tool-guard.sh         # Garde-fou runtime optionnel commandes/.env (--with-hooks)
│       └── rules/                        # 3 rules permanentes au niveau projet
│           ├── code-conventions.md       # Typage strict, taille & hygiène (glob)
│           ├── security-guardrails.md    # Garde-fous sécurité, RLS & anti-IDOR permanents (always_on)
│           └── ui-rules.md               # Règles UI/accessibilité/4pt/OKLCH permanentes (glob)
└── scripts/
    └── setup.sh                          # Installation multi-harness + doctor + check (Bash 3.2, zéro dépendance)
```

---

## Prérequis

- **Système** : macOS, Linux ou Windows (pour `npx skills add` ; `scripts/setup.sh` est 100 % compatible Bash 3.2+ macOS et Linux sans aucune dépendance externe type `yq` ou `jq`).
- **Outils recommandés** (pour les garde-fous mécaniques complets) :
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

Choisis entre l'**installation rapide des Skills** (skills uniquement) ou l'**installation Agent OS complète** (profil complet pour projet neuf ou profil `guardrails` pour projet mature) :

### Mode 1 — Installation rapide des Skills (`skills.sh`)

Installe directement les 17 skills depuis le dossier racine `skills/` dans tes agents compatibles :

```bash
npx skills add moussa-akabli/agentic-dev-kit
```

*(Note : inspecte toujours la source/version avant toute installation de skill tiers — voir [Sécurité Supply-Chain](#sécurité-supply-chain--skills-tiers)).*

### Mode 2 — Installation Agent OS complète (Skills + Rules + Mémoire + Lefthook + CI)

#### 1. Cloner le kit et vérifier son intégrité

```bash
git clone https://github.com/moussa-akabli/agentic-dev-kit.git
cd agentic-dev-kit
./scripts/setup.sh check
```

#### 2. Installer les règles globales (une seule fois par machine)

Installe `global-gemini/AGENTS.md` et les **3 rules globales** dans `~/.gemini/` (sauvegarde automatique dans `~/.gemini/AGENTS.md.bak`). Ajoute `--claude` pour installer aussi les rules globales dans `~/.claude/rules/` (sans frontmatter `trigger:`, avec sauvegarde `.bak` si existantes), et `--rules-only` si tu gères déjà ta propre stack / tes propres préférences globales :

```bash
./scripts/setup.sh global
# Antigravity/Gemini CLI + Claude Code :
./scripts/setup.sh global --claude
# Règles universelles uniquement (sans écraser/installer AGENTS.md Golden Stack) :
./scripts/setup.sh global --claude --rules-only
```

#### 3. Initialiser un projet (neuf ou déjà équipé)

Utilise `--target`, `--profile`, `--skills`, `--with-hooks` et `--dry-run` pour adapter l'installation à la maturité de ton repo :

```bash
# Prévisualiser les actions sans rien modifier :
./scripts/setup.sh init /chemin/vers/projet --target all --with-hooks --dry-run

# A. Projet neuf / Vibe Coding : kit complet (17 skills + 3 rules + mémoire + hooks + CI + tous les ponts)
./scripts/setup.sh init /chemin/vers/nouveau-projet --target all --with-hooks

# B. Projet mature / déjà équipé (utilise déjà Superpowers, Ponytail, Modern Web, etc.) :
#    Installe uniquement les garde-fous (3 rules + mémoire + DECISIONS.md + lefthook + CI + ponts, 0 skill)
./scripts/setup.sh init /chemin/vers/projet-mature --profile guardrails --target all

# C. Garde-fous + sélection à la carte de certains skills :
./scripts/setup.sh init /chemin/vers/projet-mature --profile guardrails --skills audit-skill,wrap-up,resume,02-audit-security --target all

# D. Diagnostiquer un projet initialisé à tout moment :
./scripts/setup.sh doctor /chemin/vers/projet
```

Options disponibles :
- `--target` :
  - `standard` *(défaut)* — Antigravity, Codex CLI, OpenCode, GitHub Copilot, Z.ai / ZCode
  - `claude` — `standard` + `CLAUDE.md` (`@AGENTS.md`) + symlink `.claude/skills` + `.claude/rules/*.md` (`paths:`)
  - `cursor` — `standard` + `.cursor/rules/*.mdc` (`alwaysApply` / `globs`)
  - `all` — `standard` + `claude` + `cursor`
- `--profile` :
  - `full` *(défaut)* — déploie les **17 skills** + 3 rules projet + mémoire/modèles/hooks/CI
  - `guardrails` — déploie **0 skill** par défaut (évite toute collision avec tes skills globaux) + 3 rules projet + mémoire/modèles/hooks/CI
- `--skills <liste|all|none>` : liste de noms séparés par virgules (ex. `audit-skill,wrap-up,02-audit-security`), `all`, ou `none`.
- `--with-hooks` : installe le garde-fou runtime optionnel `.agents/hooks/pre-tool-guard.sh` (et `.claude/settings.hooks.example.json` pour les cibles `claude`/`all`).
- `--dry-run` : affiche les opérations prévues sans modifier le dossier cible.

Puis dans ton projet :
1. Lance `/bootstrap-project` (ou personnalise manuellement `AGENTS.md`, `docs/DECISIONS.md` et `.github/dependabot.yml`).
2. Lance `./scripts/setup.sh doctor /chemin/vers/projet` pour vérifier qu'il ne reste plus de placeholders et que les hooks Git sont actifs.
3. Démarre chaque session avec `/resume` et clôture-la proprement avec `/wrap-up`.
4. *(Optionnel)* Ouvre `docs/` comme un **Vault Obsidian** pour naviguer visuellement dans `[[DECISIONS]]`, `[[STATE]]`, `[[LESSONS]]` et `docs/sessions/` (ajoute `.obsidian/` et `AGENTS.local.md` au `.gitignore`).

---

## Catalogue complet (17 Skills & 6 Rules)

Chaque Skill suit un cycle strict **Audit → Plan à valider → Implémentation → Récapitulatif** (ou **Brief / Verdict** en lecture seule) avec point d'arrêt obligatoire avant toute écriture ou installation. *(Note : le contenu des Skills et Rules est rédigé en anglais pour une compatibilité internationale optimale avec tous les agents).*

### Continuité de session, Workflow quotidien & Sécurité Supply-Chain (8 Skills)

| Skill | Invocation | Usage principal |
| :--- | :--- | :--- |
| `bootstrap-project` | `/bootstrap-project` | Scanner le repo et pré-remplir automatiquement `AGENTS.md` et `ADR-001` dans `docs/DECISIONS.md` |
| `resume` | `/resume` | Brief rapide de reprise à froid (lecture seule) depuis `STATE.md`, `DECISIONS.md`, `LESSONS.md` et Git |
| `wrap-up` | `/wrap-up` | Écrire un mini-rapport dans `docs/sessions/` et distiller les acquis dans `STATE.md` / `LESSONS.md` |
| `new-feature` | `/new-feature` | Cadrer une nouvelle fonctionnalité (edge cases, sécurité, plan, tests, récapitulatif) |
| `debug-fix` | `/debug-fix` | Résoudre un bug par analyse de cause racine et test de non-régression |
| `review-pr` | `/review-pr` | Revue adversariale en lecture seule (bugs, IDOR, migrations DB/rollback, YAGNI, tests manquants) |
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

- **3 Rules globales** (`global-gemini/config/rules/`) : `agent-discipline.md` (`always_on`), `git-github.md` (`always_on`), `supply-chain-safety.md` (`always_on`).
- **3 Rules projet** (`project-template/.agents/rules/`) : `security-guardrails.md` (`always_on`), `code-conventions.md` (`glob`), `ui-rules.md` (`glob`).

---

## Garde-fous mécaniques

Les bonnes intentions ne suffisent pas ; quatre couches automatiques bloquent les erreurs et failles supply-chain :

1. **Hooks Git locaux (`project-template/lefthook.yml`)** :
   - **`pre-commit`** *(en parallèle)* : blocage des secrets avec `gitleaks`, format/lint auto-détecté (`Biome`, `ESLint`, `Ruff`, `gofmt`, `cargo fmt --check`).
   - **`commit-msg`** : validation stricte du format **Conventional Commits** (`feat(scope): ...`).
   - **`pre-push`** : interdiction de pousser directement sur `main`/`master` par défaut (`ALLOW_MAIN_PUSH=1 git push` en solo), plus exécution auto-détectée de `typecheck` et `test` pour **JS/TS (`pnpm`/`npm`), Python (`uv`/`mypy`/`pyright`/`pytest`), Go (`go vet`/`go test`) et Rust (`cargo check`/`cargo test`)**.
2. **Garde-fous Runtime optionnels (`--with-hooks`)** :
   - **`.agents/hooks/pre-tool-guard.sh`** (compatible Claude Code `PreToolUse` via `.claude/settings.hooks.example.json`) : bloque mécaniquement les commandes destructrices (`rm -rf /`, `git push --force`, `git reset --hard`, `git clean -fd`, `DROP TABLE/DATABASE`, `TRUNCATE TABLE`) et la lecture directe de `.env*` (tout en autorisant `.env.example`).
3. **CI GitHub Actions (`project-template/.github/workflows/ci.yml` & `security.yml`)** :
   - **`secrets-scan`** : exécution de `gitleaks/gitleaks-action` sur l'historique.
   - **`quality-and-build`** : `pnpm install --frozen-lockfile`, `lint`, `typecheck`, `test` et `build` sur chaque PR ou push vers `main` (inclut des blocs prêts à décommenter pour `postgres:16-alpine`, `db:migrate`, `knip` et Playwright E2E).
   - **`security.yml`** : scan CVE déterministe via `google/osv-scanner-action` sur PR et chaque lundi matin (conditionné à la présence d'un lockfile pour éviter les faux échecs sur repo neuf).
   - **Épinglage par commit SHA** : toutes les actions GitHub du kit sont épinglées sur leur SHA complet (compatibles Node 24) pour éviter les détournements de tags mutables.
4. **Dependabot (`project-template/.github/dependabot.yml`)** :
   - Maintient à jour chaque semaine les commit SHA des `github-actions` sans consommer de tokens IA (avec modèles prêts à décommenter pour `npm` et `pip`).

---

## Sécurité Supply-Chain & Skills tiers

Un skill ou serveur MCP tiers hérite de tes permissions développeur (terminal, fichiers locaux, `.env`, clés SSH, tokens) :
- **`supply-chain-safety.md`** interdit toute installation aveugle (`npx skills add`, `agy plugin install`, clone GitHub) et considère toute source externe comme de la donnée brute non fiable.
- **`/audit-skill`** inspecte 100 % des fichiers en lecture seule sur **8 vecteurs** (prompt injection, Unicode caché, lecture de secrets, exfiltration réseau, exécution distante non épinglée, obfuscation, persistance dans `~/.gemini/` / `~/.claude/` / `~/.codex/` / `~/.cursor/` / `~/.config/opencode/`, et permissions excessives) avant de rendre un verdict `APPROVE` / `CAUTION` / `REJECT`.

---

## MCP recommandés & Extensions officielles

### Serveurs MCP & Boucle Mémoire
- **Serveurs MCP recommandés** : associe ce kit à des serveurs MCP de confiance comme **Context7** (documentation à jour des frameworks), **Chrome DevTools MCP** (ou Playwright pour inspection DOM, console, réseau et Core Web Vitals) ou un MCP Git/GitHub.
- **Boucle d'apprentissage continu** : à la fin de chaque session, lance `/wrap-up` pour archiver un mini-rapport dans `docs/sessions/`, actualiser `docs/memory/STATE.md` et promouvoir les pièges validés dans `docs/memory/LESSONS.md` ou `docs/DECISIONS.md`.

### Extensions officielles (à installer séparément)

À installer **à part** (sans les copier en dur dans ce repo pour profiter de leurs mises à jour continues) :

- **Google Chrome `modern-web-guidance`** *(plugin officiel Chrome / Edge / Firefox / MDN — 100 % hors-ligne)* : apporte les guides à jour sur les API navigateur modernes (`Popover API`, `View Transitions`, `Anchor Positioning`, Baseline) en complément de `/04-polish-ui`, `/05-polish-motion` et `/06-audit-perf` :
  ```bash
  npx modern-web-guidance@latest install
  # ou via Antigravity CLI :
  agy plugin install https://github.com/GoogleChrome/modern-web-guidance
  ```
- **Vercel `find-skills` (`skills.sh`)** *(option avancée uniquement)* : permet de rechercher des skills communautaires via `npx skills find`, **à n'utiliser qu'avec `/audit-skill` et la règle `supply-chain-safety.md` actifs** — ne jamais exécuter `npx skills add` sans inspection intégrale préalable des fichiers et validation explicite.

---

## Maintenance

- **Mettre à jour un projet existant proprement** : relance `./scripts/setup.sh init /chemin/vers/ton-projet --target all` (plus `--profile` / `--skills` / `--with-hooks` si souhaité ; prévisualisable avec `--dry-run`). Un manifeste local (`.agents/.agentic-dev-kit-manifest`) nettoie proprement les anciens skills/rules du kit retirés ou renommés tout en **préservant** tes skills/rules personnalisés, tout vrai dossier préexistant `.claude/skills/`, et tes fichiers de projet (`AGENTS.md`, `CLAUDE.md`, `docs/DECISIONS.md`, `docs/memory/*`, `docs/sessions/*`, `lefthook.yml`, `.github/dependabot.yml`, `.github/workflows/*.yml`).
- **Diagnostiquer un projet** : lance `./scripts/setup.sh doctor /chemin/vers/ton-projet` pour vérifier les fichiers clés, détecter les placeholders non remplis, contrôler la taille de `STATE.md` et valider les hooks/outils locaux.
- **Valider le kit après modification** : exécute `./scripts/setup.sh check` (vérifie tous les fichiers clés, les frontmatters des 6 Rules et 17 Skills, le budget cumulé des règles `always_on` `<= 1500` mots, la correspondance `name:` ↔ dossier, la syntaxe YAML/JSON/Bash, et l'absence de dossiers obsolètes ou parasites). L'auto-CI du kit exécute également ces checks + tests E2E sur Ubuntu et macOS (Bash 3.2) via `.github/workflows/ci.yml`.

---

## Contribuer & Licence

Les contributions (corrections, améliorations de checklists, support de nouveaux linters/stacks dans `lefthook.yml` ou `ci.yml`) sont les bienvenues via Pull Request :
1. Crée une branche dédiée (`feat/...`, `fix/...`, `docs/...`).
2. Vérifie que `./scripts/setup.sh check` passe avant d'ouvrir ta PR.

Distribué sous licence **MIT** — voir [LICENSE](./LICENSE).
*(Contenu du kit : **17 Skills** et **6 Rules**).*