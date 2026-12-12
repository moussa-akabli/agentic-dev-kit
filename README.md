**English** | [Français](./README.fr.md)

# agentic-dev-kit

[![License: MIT](https://img.shields.io/badge/License-MIT-blue.svg)](./LICENSE)
[![Multi-Harness](https://img.shields.io/badge/Agents-Antigravity%20%7C%20Claude%20%7C%20Codex%20%7C%20Cursor%20%7C%20Copilot%20%7C%20OpenCode%20%7C%20ZCode-black.svg)](#multi-harness-compatibility)
[![Open Standards](https://img.shields.io/badge/Standards-AGENTS.md%20%7C%20SKILL.md-green.svg)](#multi-harness-compatibility)

![agentic-dev-kit — Vibe Coding to Production](./docs/assets/hero-banner.jpg)

A complete system of **6 permanent rules**, **13 agentic skills**, and **mechanical guardrails** (Git hooks + SHA-pinned CI + CVE scanning) to ship clean software with AI coding agents — turning *vibe-coded* prototypes into secure, fast, production-ready products.

---

## Why This Kit?

Isolated prompts are not enough: on long coding sessions, agents inevitably drift or forget constraints. **`agentic-dev-kit`** combines **3 complementary layers** from a **single source of truth**:

1. **Permanent Rules (`AGENTS.md` + 6 `rules/`)**: Execution discipline, Git/PR hygiene, supply-chain & indirect prompt-injection safety, backend security guardrails, Golden Stack governance, and standing UI rules.
2. **On-Demand Skills (`skills/*/SKILL.md`)**: Loaded only when invoked (`/<name>`), each enforcing a strict **Audit → Approved Plan → Implementation → Summary** lifecycle across IDEs and terminal CLIs.
3. **Mechanical Guardrails (`lefthook.yml` + GitHub Actions + Dependabot)**: Hard secret blocking (`Gitleaks`), auto-detected lint/format (`Biome` / `ESLint` / `Ruff`), Conventional Commits validation, deterministic CVE scanning (`osv-scanner`), and commit-SHA-pinned CI actions.

---

## Multi-Harness Compatibility

Built on open standards (`AGENTS.md` + `skills/*/SKILL.md`) with zero file duplication. A single `setup.sh` script syncs your project and generates native bridges per agent:

![3-Layer Architecture & Multi-Harness Compatibility](./docs/assets/architecture-overview.jpg)

| Coding Agent / Harness | `AGENTS.md` | Skills Path | Rules Path | Install Command |
| :--- | :--- | :--- | :--- | :--- |
| **Google Antigravity** | `AGENTS.md` + `~/.gemini/AGENTS.md` | `.agents/skills/` | `.agents/rules/` + `~/.gemini/config/rules/` | `--target standard` + `global` |
| **Claude Code** | `CLAUDE.md` (`@AGENTS.md`) | `.claude/skills/` *(symlink → `../.agents/skills`)* | `.claude/rules/*.md` (`paths:`) + `~/.claude/rules/` | `--target claude` + `global --claude` |
| **OpenAI Codex CLI** | `AGENTS.md` | `.agents/skills/` | `.agents/rules/` | `--target standard` or `npx skills add` |
| **OpenCode** | `AGENTS.md` | `.agents/skills/` | `.agents/rules/` | `--target standard` or `npx skills add` |
| **Cursor** | `AGENTS.md` | `.agents/skills/` | `.cursor/rules/*.mdc` (`alwaysApply` / `globs`) | `--target cursor` |
| **GitHub Copilot** | `AGENTS.md` | `.agents/skills/` | `.agents/rules/` | `--target standard` or `npx skills add` |
| **Z.ai / ZCode** | `AGENTS.md` | `.agents/skills/` | `.agents/rules/` | `--target standard` or `npx skills add` |

---

## Repository Architecture

```text
agentic-dev-kit/
├── README.md                             # Primary English documentation
├── README.fr.md                          # French documentation
├── LICENSE
├── .gitignore
├── docs/
│   └── assets/                           # README visuals & promo intro bumper
│       ├── hero-banner.jpg
│       ├── architecture-overview.jpg
│       └── intro-bumper.mp4
├── .github/                              # Kit self-CI (macOS Bash 3.2 + Ubuntu E2E tests)
│   ├── dependabot.yml
│   └── workflows/
│       └── ci.yml
├── skills/                               # Single canonical source of 13 Skills (npx skills compatible)
│   ├── new-feature/SKILL.md
│   ├── debug-fix/SKILL.md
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
├── global-gemini/                        # Global governance & 3 always-on rules
│   ├── AGENTS.md                         # Dependency governance & Open-Source Golden Stack
│   └── config/
│       └── rules/
│           ├── agent-discipline.md       # Execution discipline (always_on)
│           ├── git-github.md             # Branches, Conventional Commits, PR rules (always_on)
│           └── supply-chain-safety.md    # 3rd-party safety & anti-injection defense (always_on)
├── project-template/                     # Template deployed into each target project
│   ├── AGENTS.md                         # Project identity card
│   ├── lefthook.yml                      # Auto-adapting local Git hooks (Gitleaks, Biome/ESLint/Ruff)
│   ├── docs/
│   │   └── DECISIONS.md                  # Architecture Decision Records (ADR)
│   ├── .github/
│   │   ├── dependabot.yml                # Weekly updates for SHA-pinned GitHub Actions (+ stack)
│   │   └── workflows/
│   │       ├── ci.yml                    # SHA-pinned CI (Gitleaks + Lint/Typecheck/Test/Build + Postgres template)
│   │       └── security.yml              # Weekly & PR CVE scan via OSV-Scanner
│   └── .agents/
│       └── rules/                        # 3 project-level permanent rules
│           ├── code-conventions.md       # Strict typing, size limits & error hygiene (glob)
│           ├── security-guardrails.md    # Always-on security, RLS & anti-IDOR rules (always_on)
│           └── ui-rules.md               # Standing UI/a11y/4pt/OKLCH rules (glob)
└── scripts/
    └── setup.sh                          # Multi-harness setup (Bash 3.2 compatible, zero extra deps)
```

---

## Prerequisites

- **OS**: macOS, Linux, or Windows (for `npx skills add`; `scripts/setup.sh` is 100% macOS Bash 3.2+ and Linux compatible with zero external dependencies like `yq` or `jq`).
- **Recommended local tools** (for full Agent OS guardrails):
  - `git`
  - [`gitleaks`](https://github.com/gitleaks/gitleaks) — secret scanning in pre-commit hooks and CI
  - [`lefthook`](https://github.com/evilmartians/lefthook) — fast local Git hook runner
  - `pnpm` — default JS/TS package manager
  - [`osv-scanner`](https://github.com/google/osv-scanner) *(optional locally, runs in CI)* — deterministic CVE scanning on lockfiles

On macOS:

```bash
brew install gitleaks lefthook pnpm osv-scanner
```

---

## Quick Start

Choose between **Quick Skills Install** (skills only) or **Full Agent OS Install** (modular profiles for greenfield or mature codebases):

### Mode 1 — Quick Skills Install (`skills.sh`)

Install all 13 skills directly into your coding agents from the root `skills/` directory:

```bash
npx skills add moussa-akabli/agentic-dev-kit
```

*(Note: verify your target version/source before running third-party skill installs — see [Supply-Chain Safety](#supply-chain-safety--third-party-skills)).*

### Mode 2 — Full Agent OS Install (Skills + Rules + Lefthook + CI)

#### 1. Clone and verify kit integrity

```bash
git clone https://github.com/moussa-akabli/agentic-dev-kit.git
cd agentic-dev-kit
./scripts/setup.sh check
```

#### 2. Install global rules (once per machine)

Installs `global-gemini/AGENTS.md` and the **3 global rules** into `~/.gemini/` (backing up existing `AGENTS.md` to `AGENTS.md.bak`). Pass `--claude` to also install the global rules into `~/.claude/rules/` (with `.bak` backups and `trigger:` frontmatter stripped), and `--rules-only` if you already manage your own Golden Stack / tooling preferences:

```bash
./scripts/setup.sh global
# Antigravity/Gemini CLI + Claude Code:
./scripts/setup.sh global --claude
# Rules only (skip global Golden Stack AGENTS.md):
./scripts/setup.sh global --claude --rules-only
```

#### 3. Initialize a project (new or already-equipped)

Use `--target`, `--profile`, and `--skills` to match your exact setup:

```bash
# A. New / Vibe-coded project: full kit (13 skills + 3 rules + hooks + CI + all harness bridges)
./scripts/setup.sh init /path/to/new-project --target all

# B. Mature / Already-equipped project (already using Superpowers, Ponytail, Modern Web, etc.):
#    Installs only guardrails (3 rules + DECISIONS.md + lefthook + CI + harness bridges, 0 skills)
./scripts/setup.sh init /path/to/mature-project --profile guardrails --target all

# C. Guardrails + cherry-picked skills only:
./scripts/setup.sh init /path/to/mature-project --profile guardrails --skills audit-skill,02-audit-security --target all
```

Available options:
- `--target`:
  - `standard` *(default)* — Antigravity, Codex CLI, OpenCode, GitHub Copilot, Z.ai / ZCode
  - `claude` — `standard` + `CLAUDE.md` (`@AGENTS.md`) + `.claude/skills` symlink + `.claude/rules/*.md` (`paths:`)
  - `cursor` — `standard` + `.cursor/rules/*.mdc` (`alwaysApply` / `globs`)
  - `all` — `standard` + `claude` + `cursor`
- `--profile`:
  - `full` *(default)* — deploys all **13 skills** + 3 project rules + templates/hooks/CI
  - `guardrails` — deploys **0 skills** by default (avoids skill collisions on existing setups) + 3 project rules + templates/hooks/CI
- `--skills <list|all|none>`: comma-separated skill names (e.g. `audit-skill,02-audit-security`), `all`, or `none`.

Next inside your project:
1. Customize `AGENTS.md` (exact stack, commands, architecture, sensitive paths), `docs/DECISIONS.md`, and `.github/dependabot.yml` (uncomment `npm` or `pip` as needed).
2. If your tests require a database, uncomment the `postgres:16-alpine` service & `db:migrate` block inside `.github/workflows/ci.yml`.
3. If the project did not have `.git` yet during `init`, run `lefthook install` after `git init`.
4. Open the project in your coding agent and verify the installed **Rules** and **Skills** are detected.

---

## Complete Catalog (13 Skills & 6 Rules)

Every Skill enforces a strict **Audit → Approved Plan → Implementation → Summary** workflow (or **Verdict** for `/audit-skill`) with a mandatory stop gate before any write or install.

### Daily Workflow & Supply-Chain Safety (4 Skills)

| Skill | Command | Purpose |
| :--- | :--- | :--- |
| `new-feature` | `/new-feature` | Scope a new feature cleanly (edge cases, server security, plan, tests, summary) |
| `debug-fix` | `/debug-fix` | Resolve bugs through strict root-cause analysis and a failing regression test first |
| `ship-pr` | `/ship-pr` | Audit diff hygiene, run checks, and prepare atomic Conventional Commits & PR draft |
| `audit-skill` | `/audit-skill` | Read-only 8-vector security audit of any third-party skill or plugin before install |

### Specialized Audits & Polish (9 Skills)

| Skill | Command | Domain Covered |
| :--- | :--- | :--- |
| `01-audit-arch` | `/01-audit-arch` | Dead code, unused deps, oversized files, boundaries, strict typing |
| `02-audit-security` | `/02-audit-security` | IDOR/BOLA, secrets, server validation, transactions, idempotency, rate limits, CVEs |
| `03-audit-tests` | `/03-audit-tests` | 80/20 test safety net (critical user flows, anti-over-mocking) |
| `04-polish-ui` | `/04-polish-ui` | 15 canonical UI rules: typography, WCAG AA contrast, 4pt grid, concentric radii, OKLCH |
| `05-polish-motion` | `/05-polish-motion` | Restrained GPU-only micro-interactions, interruptibility, and `prefers-reduced-motion` |
| `06-audit-perf` | `/06-audit-perf` | Core Web Vitals (LCP, INP, CLS), JS bundle splitting, fonts, network waterfalls, memory |
| `07-audit-seo` | `/07-audit-seo` | Technical SEO, OpenGraph/Twitter, `robots.txt`, `sitemap.xml`, JSON-LD & GEO (`noindex` private) |
| `08-audit-cro` | `/08-audit-cro` | Landing clarity, signup/pricing friction, empty states/onboarding, privacy-friendly analytics |
| `09-polish-mobile` | `/09-polish-mobile` | 10 mobile rules (thumb zone, safe areas, keyboard, touch targets, haptics, Dynamic Type, 60/120fps) |

### Permanent Rules (6 Rules)

- **3 Global Rules** (`global-gemini/config/rules/`): `agent-discipline.md` (`always_on`), `git-github.md` (`always_on`), `supply-chain-safety.md` (`always_on`).
- **3 Project Rules** (`project-template/.agents/rules/`): `security-guardrails.md` (`always_on`), `code-conventions.md` (`glob`), `ui-rules.md` (`glob`).

---

## Mechanical Guardrails

Good intentions are never enough; three automated layers physically catch mistakes and supply-chain issues:

1. **Local Git Hooks (`project-template/lefthook.yml`)**:
   - **`pre-commit`** *(parallel)*: Blocks leaked secrets via `gitleaks`; auto-detects and runs `Biome`, `ESLint` (warning-tolerant by default; `--max-warnings=0` optional), or `Ruff`.
   - **`commit-msg`**: Enforces **Conventional Commits** (`feat(scope): ...`).
   - **`pre-push`**: Blocks direct pushes to `main`/`master` by default (use `ALLOW_MAIN_PUSH=1 git push` for solo workflows without disabling `typecheck` & `test`) and runs auto-detected `typecheck` and `test`.
2. **GitHub Actions CI (`project-template/.github/workflows/ci.yml` & `security.yml`)**:
   - **`secrets-scan`**: Runs `gitleaks/gitleaks-action` across commit history.
   - **`quality-and-build`**: Runs `pnpm install --frozen-lockfile`, `lint`, `typecheck`, `test`, and `build` on every PR and push to `main` (includes ready-to-uncomment `postgres:16-alpine`, `db:migrate`, `knip`, and Playwright E2E steps).
   - **`security.yml`**: Deterministic CVE scan via `google/osv-scanner-action` on PRs and weekly on Mondays (safely skipped if no lockfile exists yet).
   - **Full Commit-SHA Pinning**: Every third-party GitHub Action is pinned to its full commit SHA (Node 24 ready) to mitigate tag-hijacking attacks.
3. **Dependabot (`project-template/.github/dependabot.yml`)**:
   - Automatically keeps pinned `github-actions` commit SHAs up to date weekly with zero AI token cost (with ready-to-uncomment configs for `npm` and `pip`).

---

## Supply-Chain Safety & Third-Party Skills

Any third-party skill or MCP package inherits your developer permissions (shell, files, `.env`, SSH keys, tokens). Before adding external skills:
- **`supply-chain-safety.md`** forbids blind installation (`npx skills add`, `agy plugin install`, GitHub clones) and treats external text/web/issue payloads strictly as untrusted data.
- **`/audit-skill`** inspects 100% of files in read-only mode across **8 security vectors** (prompt injection, hidden Unicode, secret harvesting, network exfiltration, unpinned remote exec, obfuscation, persistence hooks in `~/.gemini/` / `~/.claude/` / `~/.codex/` / `~/.cursor/` / `~/.config/opencode/`, and excessive permissions) and outputs an `APPROVE` / `CAUTION` / `REJECT` verdict.

---

## Recommended MCPs & Official Extensions

### Recommended MCP Servers & `/learn` Loop
- **MCP servers**: Pair this kit with trusted MCP servers such as **Context7** (up-to-date framework docs), **Chrome DevTools MCP** (or Playwright for DOM, console, network, and Core Web Vitals checks), and a Git/GitHub MCP.
- **Continuous learning loop**: After resolving a bug via `/debug-fix` or confirming an architecture decision, use `/learn` (or append directly to `AGENTS.md` / `CLAUDE.md` / `docs/DECISIONS.md`) to turn recurring traps into permanent rules.

### Official Extensions (Install Separately)

Do not vendor external plugins into this repo so you receive upstream updates cleanly:

- **Google Chrome `modern-web-guidance`** *(official Chrome / Edge / Firefox / MDN plugin — 100% offline)*: provides up-to-date browser API guidance (`Popover API`, `View Transitions`, `Anchor Positioning`, Baseline) alongside `/04-polish-ui`, `/05-polish-motion`, and `/06-audit-perf`:
  ```bash
  npx modern-web-guidance@latest install
  # or via Antigravity CLI:
  agy plugin install https://github.com/GoogleChrome/modern-web-guidance
  ```
- **Vercel `find-skills` (`skills.sh`)** *(advanced option only)*: searches community skills via `npx skills find`. **Use only with `/audit-skill` and `supply-chain-safety.md` active** — never run `npx skills add` on external repos without full file inspection and explicit approval.

---

## Maintenance

- **Update an existing project cleanly**: Re-run `./scripts/setup.sh init /path/to/project --target all` (plus `--profile` / `--skills` if customized). A local manifest (`.agents/.agentic-dev-kit-manifest`) cleanly removes any retired/renamed kit skills or rules while **never touching** custom user-created skills/rules, pre-existing non-symlink `.claude/skills/`, or customized project files (`AGENTS.md`, `CLAUDE.md`, `docs/DECISIONS.md`, `lefthook.yml`, `.github/dependabot.yml`, `.github/workflows/*.yml`).
- **Validate the kit after edits**: Run `./scripts/setup.sh check` (verifies all required files, frontmatters across all 6 Rules and 13 Skills, `name:` ↔ folder alignment, YAML syntax for root & template CI/Dependabot/Lefthook, and absence of legacy/stray directories). Kit self-CI also runs these checks + E2E tests on Ubuntu and macOS (Bash 3.2) via `.github/workflows/ci.yml`.

---

## Contributing & License

Contributions (fixes, checklist refinements, additional linters/stacks in `lefthook.yml` or `ci.yml`) are welcome via Pull Request:
1. Create a dedicated branch (`feat/...`, `fix/...`, `docs/...`).
2. Verify `./scripts/setup.sh check` passes before opening your PR.

Distributed under the **MIT License** — see [LICENSE](./LICENSE).
*(Kit contents: **13 Skills** and **6 Rules**).*
