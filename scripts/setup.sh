#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

usage() {
  cat <<EOF
Usage: ./scripts/setup.sh <commande> [arguments]

Commandes :
  global                 Installe les règles globales dans ~/.gemini/
  init <chemin-projet>   Initialise (ou met à jour) un projet avec .agents/, CI et lefthook
  check                  Vérifie l'intégrité du kit (frontmatters rules/skills et fichiers clés)

Exemples :
  ./scripts/setup.sh global
  ./scripts/setup.sh init ../mon-saas
  ./scripts/setup.sh check
EOF
}

check_tools() {
  local missing=0
  for tool in gitleaks lefthook pnpm; do
    if ! command -v "$tool" >/dev/null 2>&1; then
      echo "⚠️  Outil non installé : $tool"
      missing=1
    fi
  done
  if [ "$missing" -eq 1 ]; then
    echo "💡 Sur macOS : brew install gitleaks lefthook pnpm"
  fi
}

cmd_global() {
  local dest="$HOME/.gemini"
  mkdir -p "$dest/config/rules"

  if [ -f "$dest/AGENTS.md" ]; then
    cp "$dest/AGENTS.md" "$dest/AGENTS.md.bak"
    echo "📦 Sauvegarde créée : $dest/AGENTS.md.bak"
  fi

  cp "$REPO_ROOT/global-gemini/AGENTS.md" "$dest/AGENTS.md"
  cp "$REPO_ROOT/global-gemini/config/rules/"*.md "$dest/config/rules/"

  echo "✅ Règles globales installées dans $dest"
  check_tools
}

cmd_init() {
  local raw_target="${1:-}"
  if [ -z "$raw_target" ] || [ ! -d "$raw_target" ]; then
    echo "❌ Indique un dossier projet existant. Exemple : ./scripts/setup.sh init ../mon-app"
    exit 1
  fi

  local target
  target="$(cd "$raw_target" && pwd)"
  local tpl="$REPO_ROOT/project-template"

  if [ ! -d "$tpl/.agents" ]; then
    echo "❌ Dossier introuvable : $tpl/.agents (vérifie que project-template/.agents existe)."
    exit 1
  fi

  mkdir -p "$target/.agents" "$target/.github/workflows" "$target/docs"

  # Met toujours à jour .agents/ (3 rules + 12 skills)
  cp -R "$tpl/.agents/." "$target/.agents/"
  find "$target/.agents" -name ".DS_Store" -delete
  echo "✅ .agents/ (3 rules + 12 skills) copié dans $target"

  # Ne jamais écraser les fichiers déjà personnalisés dans le projet
  copy_if_missing() {
    local src="$1"
    local dst="$2"
    local label="$3"
    if [ -f "$dst" ]; then
      echo "⏭️  Conservé (déjà existant) : $label"
    else
      cp "$src" "$dst"
      echo "✅ Créé : $label"
    fi
  }

  copy_if_missing "$tpl/AGENTS.md" "$target/AGENTS.md" "AGENTS.md"
  copy_if_missing "$tpl/docs/DECISIONS.md" "$target/docs/DECISIONS.md" "docs/DECISIONS.md"
  copy_if_missing "$tpl/lefthook.yml" "$target/lefthook.yml" "lefthook.yml"
  copy_if_missing "$tpl/.github/workflows/ci.yml" "$target/.github/workflows/ci.yml" ".github/workflows/ci.yml"

  # Active les hooks Git automatiquement si le projet est un repo Git et lefthook est présent
  if [ -d "$target/.git" ] && command -v lefthook >/dev/null 2>&1; then
    (cd "$target" && lefthook install)
    echo "✅ Hooks Git activés via lefthook"
  else
    echo "ℹ️  Pense à lancer 'lefthook install' dans $target après 'git init'."
  fi

  check_tools
  echo ""
  echo "🚀 Prochaines étapes dans $target :"
  echo "   1. Personnalise AGENTS.md et docs/DECISIONS.md"
  echo "   2. Ouvre le projet dans Antigravity et tape /skills pour vérifier les 12 skills"
}

cmd_check() {
  local errors=0
  echo "🔍 Vérification de $REPO_ROOT ..."

  # 1. Fichiers obligatoires
  for path in \
    "README.md" \
    "LICENSE" \
    ".gitignore" \
    "global-gemini/AGENTS.md" \
    "global-gemini/config/rules/agent-discipline.md" \
    "global-gemini/config/rules/git-github.md" \
    "project-template/AGENTS.md" \
    "project-template/lefthook.yml" \
    "project-template/docs/DECISIONS.md" \
    "project-template/.github/workflows/ci.yml"; do
    if [ ! -f "$REPO_ROOT/$path" ]; then
      echo "❌ Fichier manquant : $path"
      errors=1
    fi
  done

  # 2. Frontmatter trigger: dans toutes les rules
  local bad_rules
  bad_rules="$(find "$REPO_ROOT" -path "*/rules/*.md" -exec grep -L "^trigger:" {} + || true)"
  if [ -n "$bad_rules" ]; then
    echo "❌ Rules sans 'trigger:' :"
    echo "$bad_rules"
    errors=1
  fi

  # 3. Frontmatter name: dans tous les SKILL.md
  local bad_skills
  bad_skills="$(find "$REPO_ROOT" -name "SKILL.md" -exec grep -L "^name:" {} + || true)"
  if [ -n "$bad_skills" ]; then
    echo "❌ Skills sans 'name:' :"
    echo "$bad_skills"
    errors=1
  fi

  # 4. Compteurs attendus (5 rules, 12 skills)
  local rule_count skill_count
  rule_count="$(find "$REPO_ROOT" -path "*/rules/*.md" | wc -l | tr -d ' ')"
  skill_count="$(find "$REPO_ROOT/project-template/.agents/skills" -mindepth 2 -maxdepth 2 -name "SKILL.md" | wc -l | tr -d ' ')"
  if [ "$rule_count" -ne 5 ]; then
    echo "❌ Nombre de rules inattendu : $rule_count (attendu : 5)"
    errors=1
  fi
  if [ "$skill_count" -ne 12 ]; then
    echo "❌ Nombre de skills inattendu : $skill_count (attendu : 12)"
    errors=1
  fi

  # 5. Vérification dossiers cachés et absence de .gemini imbriqué
  if [ -d "$REPO_ROOT/project-template/agent" ] || [ -d "$REPO_ROOT/project-template/agents" ] || [ -d "$REPO_ROOT/project-template/github" ]; then
    echo "❌ Attention : utilise '.agents/' et '.github/' (avec le point) dans project-template/."
    errors=1
  fi
  if [ -d "$REPO_ROOT/global-gemini/.gemini" ]; then
    echo "❌ Dossier parasite détecté : global-gemini/.gemini/"
    errors=1
  fi

  if [ "$errors" -eq 0 ]; then
    echo "✅ Tout est 100 % valide (5 rules, 12 skills) !"
  else
    exit 1
  fi
}

case "${1:-}" in
  global) cmd_global ;;
  init)   cmd_init "${2:-}" ;;
  check)  cmd_check ;;
  *)      usage; exit 1 ;;
esac