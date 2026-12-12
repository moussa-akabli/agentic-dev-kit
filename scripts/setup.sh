#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

EXPECTED_RULES=6
EXPECTED_SKILLS=13

usage() {
  cat <<EOF
Usage: ./scripts/setup.sh <command> [options]

Commands:
  global [--claude]
      Install global rules into ~/.gemini/ (and ~/.claude/rules/ if --claude is set)

  init <project-path> [--target standard|claude|cursor|all]
      Initialize or update a project with rules, skills, lefthook, and CI
      Default target: standard

      Targets:
        standard  Antigravity, Codex CLI, OpenCode, GitHub Copilot, Z.ai / ZCode
                  (.agents/skills/, .agents/rules/, AGENTS.md, docs/DECISIONS.md, CI, lefthook)
        claude    Includes standard + CLAUDE.md, .claude/skills -> ../.agents/skills, .claude/rules/*.md
        cursor    Includes standard + .cursor/rules/*.mdc
        all       Applies standard + claude + cursor

  check
      Validate repository integrity (rules, skills, YAML syntax, docs, and no stray dirs)

Examples:
  ./scripts/setup.sh global
  ./scripts/setup.sh global --claude
  ./scripts/setup.sh init ../my-saas
  ./scripts/setup.sh init ../my-saas --target all
  ./scripts/setup.sh check
EOF
}

check_tools() {
  local missing=0
  local tool
  for tool in gitleaks lefthook pnpm; do
    if ! command -v "$tool" >/dev/null 2>&1; then
      echo "⚠️  Tool not installed: $tool"
      missing=1
    fi
  done
  if [ "$missing" -eq 1 ]; then
    echo "💡 On macOS: brew install gitleaks lefthook pnpm"
  fi
  if ! command -v osv-scanner >/dev/null 2>&1; then
    echo "ℹ️  Optional tool (local CVE scan): osv-scanner (brew install osv-scanner)"
  fi
}

# Convert a rule markdown file from canonical frontmatter (trigger/globs/description)
# to Claude Code (.claude/rules/*.md) or Cursor (.cursor/rules/*.mdc) format.
# Uses POSIX awk for full compatibility with macOS Bash 3.2 and minimal Linux environments.
convert_rule_file() {
  local mode="$1"
  local src="$2"
  local dst="$3"

  awk -v mode="$mode" '
    function trim(s) {
      sub(/^[[:space:]]+/, "", s)
      sub(/[[:space:]]+$/, "", s)
      return s
    }
    function unquote(s,    first, last) {
      s = trim(s)
      if (length(s) >= 2) {
        first = substr(s, 1, 1)
        last = substr(s, length(s), 1)
        if ((first == "\"" && last == "\"") || (first == "\047" && last == "\047")) {
          s = substr(s, 2, length(s) - 2)
        }
      }
      return s
    }
    function yaml_escape(s) {
      gsub(/\\/, "\\\\", s)
      gsub(/"/, "\\\"", s)
      return s
    }
    function emit_claude_paths(raw,    i, ch, depth, buf, item) {
      depth = 0
      buf = ""
      for (i = 1; i <= length(raw); i++) {
        ch = substr(raw, i, 1)
        if (ch == "{") {
          depth++
          buf = buf ch
        } else if (ch == "}") {
          if (depth > 0) depth--
          buf = buf ch
        } else if (ch == "," && depth == 0) {
          item = unquote(buf)
          if (length(item) > 0) {
            printf "  - \"%s\"\n", yaml_escape(item)
          }
          buf = ""
        } else {
          buf = buf ch
        }
      }
      item = unquote(buf)
      if (length(item) > 0) {
        printf "  - \"%s\"\n", yaml_escape(item)
      }
    }
    BEGIN {
      in_fm = 0
      body_started = 0
      body_count = 0
      trigger = ""
      globs = ""
      desc = ""
    }
    {
      sub(/\r$/, "", $0)
      if (NR == 1 && $0 == "---") {
        in_fm = 1
        next
      }
      if (in_fm == 1) {
        if ($0 == "---") {
          in_fm = 2
          next
        }
        if ($0 ~ /^trigger:[[:space:]]*/) {
          val = $0
          sub(/^trigger:[[:space:]]*/, "", val)
          trigger = unquote(val)
        } else if ($0 ~ /^globs:[[:space:]]*/) {
          val = $0
          sub(/^globs:[[:space:]]*/, "", val)
          globs = unquote(val)
        } else if ($0 ~ /^description:[[:space:]]*/) {
          val = $0
          sub(/^description:[[:space:]]*/, "", val)
          desc = unquote(val)
        }
        next
      }
      if (body_started == 0 && $0 ~ /^[[:space:]]*$/) {
        next
      }
      body_started = 1
      body[++body_count] = $0
    }
    END {
      if (mode == "claude") {
        if (trigger == "glob" && length(globs) > 0) {
          print "---"
          print "paths:"
          emit_claude_paths(globs)
          print "---"
          print ""
        }
      } else if (mode == "cursor") {
        print "---"
        printf "description: \"%s\"\n", yaml_escape(desc)
        if (trigger == "glob") {
          printf "globs: \"%s\"\n", yaml_escape(globs)
          print "alwaysApply: false"
        } else {
          print "alwaysApply: true"
        }
        print "---"
        print ""
      }
      for (i = 1; i <= body_count; i++) {
        print body[i]
      }
    }
  ' "$src" > "$dst"
}

copy_if_missing() {
  local src="$1"
  local dst="$2"
  local label="$3"
  if [ -f "$dst" ]; then
    echo "⏭️  Kept (already exists): $label"
  else
    cp "$src" "$dst"
    echo "✅ Created: $label"
  fi
}

cmd_global() {
  local install_claude=0

  while [ "$#" -gt 0 ]; do
    case "$1" in
      --claude)
        install_claude=1
        shift
        ;;
      -h|--help)
        usage
        exit 0
        ;;
      *)
        echo "❌ Unknown option for 'global': $1"
        usage
        exit 1
        ;;
    esac
  done

  local dest="$HOME/.gemini"
  mkdir -p "$dest/config/rules"

  if [ -f "$dest/AGENTS.md" ]; then
    cp "$dest/AGENTS.md" "$dest/AGENTS.md.bak"
    echo "📦 Backup created: $dest/AGENTS.md.bak"
  fi

  cp "$REPO_ROOT/global-gemini/AGENTS.md" "$dest/AGENTS.md"
  cp "$REPO_ROOT/global-gemini/config/rules/"*.md "$dest/config/rules/"
  find "$dest/config/rules" -name ".DS_Store" -delete

  echo "✅ Global rules installed in $dest"

  if [ "$install_claude" -eq 1 ]; then
    local claude_rules_dir="$HOME/.claude/rules"
    local rule_file base_name dst_file
    mkdir -p "$claude_rules_dir"
    for rule_file in "$REPO_ROOT/global-gemini/config/rules/"*.md; do
      [ -f "$rule_file" ] || continue
      base_name="$(basename "$rule_file")"
      dst_file="$claude_rules_dir/$base_name"
      if [ -f "$dst_file" ]; then
        cp "$dst_file" "$dst_file.bak"
        echo "📦 Backup created: $dst_file.bak"
      fi
      convert_rule_file "claude" "$rule_file" "$dst_file"
    done
    echo "✅ Global rules installed for Claude Code in $claude_rules_dir (trigger frontmatter stripped)"
    echo "ℹ️  Optional: review $REPO_ROOT/global-gemini/AGENTS.md if you also want Golden Stack guidance in ~/.claude/CLAUDE.md"
  fi

  check_tools
}

apply_standard_target() {
  local target="$1"
  local tpl="$REPO_ROOT/project-template"

  if [ ! -d "$REPO_ROOT/skills" ]; then
    echo "❌ Missing directory: $REPO_ROOT/skills"
    exit 1
  fi
  if [ ! -d "$tpl/.agents/rules" ]; then
    echo "❌ Missing directory: $tpl/.agents/rules"
    exit 1
  fi

  mkdir -p "$target/.agents/skills" "$target/.agents/rules" "$target/.github/workflows" "$target/docs"

  cp -R "$REPO_ROOT/skills/." "$target/.agents/skills/"
  cp -R "$tpl/.agents/rules/." "$target/.agents/rules/"
  find "$target/.agents" -name ".DS_Store" -delete
  echo "✅ .agents/ (3 project rules + $EXPECTED_SKILLS skills) synced into $target"

  copy_if_missing "$tpl/AGENTS.md" "$target/AGENTS.md" "AGENTS.md"
  copy_if_missing "$tpl/docs/DECISIONS.md" "$target/docs/DECISIONS.md" "docs/DECISIONS.md"
  copy_if_missing "$tpl/lefthook.yml" "$target/lefthook.yml" "lefthook.yml"
  if [ -f "$tpl/.github/dependabot.yml" ]; then
    copy_if_missing "$tpl/.github/dependabot.yml" "$target/.github/dependabot.yml" ".github/dependabot.yml"
  fi
  copy_if_missing "$tpl/.github/workflows/ci.yml" "$target/.github/workflows/ci.yml" ".github/workflows/ci.yml"
  if [ -f "$tpl/.github/workflows/security.yml" ]; then
    copy_if_missing "$tpl/.github/workflows/security.yml" "$target/.github/workflows/security.yml" ".github/workflows/security.yml"
  fi
}

apply_claude_target() {
  local target="$1"
  local tpl="$REPO_ROOT/project-template"
  local claude_md="$target/CLAUDE.md"
  local claude_dir="$target/.claude"
  local claude_skills="$claude_dir/skills"
  local claude_rules="$claude_dir/rules"

  mkdir -p "$claude_rules"

  if [ -f "$claude_md" ]; then
    echo "⏭️  Kept (already exists): CLAUDE.md"
  else
    cat <<'EOF' > "$claude_md"
@AGENTS.md

- Project rules are loaded automatically from `.claude/rules/`.
- Project skills are available in `.claude/skills/` (`-> ../.agents/skills`).
EOF
    echo "✅ Created: CLAUDE.md"
  fi

  if [ -e "$claude_skills" ] && [ ! -L "$claude_skills" ]; then
    echo "⚠️  Kept (existing non-symlink path): .claude/skills — link manually to ../.agents/skills if desired"
  else
    ln -sfn "../.agents/skills" "$claude_skills"
    echo "✅ Linked: .claude/skills -> ../.agents/skills"
  fi

  local rule_file base_name
  for rule_file in "$tpl/.agents/rules/"*.md; do
    [ -f "$rule_file" ] || continue
    base_name="$(basename "$rule_file")"
    convert_rule_file "claude" "$rule_file" "$claude_rules/$base_name"
  done
  echo "✅ Generated Claude Code rules in .claude/rules/"
}

apply_cursor_target() {
  local target="$1"
  local tpl="$REPO_ROOT/project-template"
  local cursor_rules="$target/.cursor/rules"

  mkdir -p "$cursor_rules"

  local rule_file base_name stem
  for rule_file in "$tpl/.agents/rules/"*.md; do
    [ -f "$rule_file" ] || continue
    base_name="$(basename "$rule_file")"
    stem="${base_name%.md}"
    convert_rule_file "cursor" "$rule_file" "$cursor_rules/$stem.mdc"
  done
  echo "✅ Generated Cursor rules in .cursor/rules/*.mdc"
}

cmd_init() {
  local raw_target=""
  local harness_target="standard"

  while [ "$#" -gt 0 ]; do
    case "$1" in
      --target)
        if [ "$#" -lt 2 ] || [ -z "${2:-}" ]; then
          echo "❌ Missing value for --target (expected: standard|claude|cursor|all)"
          exit 1
        fi
        harness_target="$2"
        shift 2
        ;;
      --target=*)
        harness_target="${1#--target=}"
        shift
        ;;
      -h|--help)
        usage
        exit 0
        ;;
      -*)
        echo "❌ Unknown option for 'init': $1"
        usage
        exit 1
        ;;
      *)
        if [ -n "$raw_target" ]; then
          echo "❌ Unexpected argument: $1"
          usage
          exit 1
        fi
        raw_target="$1"
        shift
        ;;
    esac
  done

  if [ -z "$raw_target" ] || [ ! -d "$raw_target" ]; then
    echo "❌ Provide an existing project directory. Example: ./scripts/setup.sh init ../my-app --target all"
    exit 1
  fi

  case "$harness_target" in
    standard|claude|cursor|all) ;;
    *)
      echo "❌ Invalid --target '$harness_target' (expected: standard, claude, cursor, or all)"
      exit 1
      ;;
  esac

  local target
  target="$(cd "$raw_target" && pwd)"

  apply_standard_target "$target"

  case "$harness_target" in
    claude)
      apply_claude_target "$target"
      ;;
    cursor)
      apply_cursor_target "$target"
      ;;
    all)
      apply_claude_target "$target"
      apply_cursor_target "$target"
      ;;
  esac

  # Activate Git hooks automatically if target is a Git repo and lefthook is available
  if [ -d "$target/.git" ] && command -v lefthook >/dev/null 2>&1; then
    (cd "$target" && lefthook install)
    echo "✅ Git hooks installed via lefthook"
  else
    echo "ℹ️  Remember to run 'lefthook install' inside $target after 'git init'."
  fi

  check_tools
  echo ""
  echo "🚀 Next steps in $target (target: $harness_target):"
  echo "   1. Customize AGENTS.md, docs/DECISIONS.md, and .github/dependabot.yml"
  echo "   2. Open your project in your coding agent (Antigravity, Claude Code, Codex CLI, OpenCode, Cursor, Copilot, or ZCode)"
  echo "      and verify that the $EXPECTED_SKILLS skills and project rules are detected"
}

validate_yaml_file() {
  local yaml_file="$1"
  if command -v ruby >/dev/null 2>&1; then
    if ! ruby -EUTF-8 -ryaml -e 'YAML.load_file(ARGV[0])' "$yaml_file" >/dev/null 2>&1; then
      return 1
    fi
    return 0
  elif command -v python3 >/dev/null 2>&1 && python3 -c "import yaml" >/dev/null 2>&1; then
    if ! python3 -c 'import sys, yaml; yaml.safe_load(open(sys.argv[1], encoding="utf-8"))' "$yaml_file" >/dev/null 2>&1; then
      return 1
    fi
    return 0
  else
    echo "⚠️  No YAML parser found (ruby or python3+PyYAML) to validate: $yaml_file"
    return 0
  fi
}

extract_fm_value() {
  local file="$1"
  local key="$2"
  awk -v k="$key" '
    function trim(s) {
      sub(/^[[:space:]]+/, "", s)
      sub(/[[:space:]]+$/, "", s)
      return s
    }
    function unquote(s,    first, last) {
      s = trim(s)
      if (length(s) >= 2) {
        first = substr(s, 1, 1)
        last = substr(s, length(s), 1)
        if ((first == "\"" && last == "\"") || (first == "\047" && last == "\047")) {
          s = substr(s, 2, length(s) - 2)
        }
      }
      return s
    }
    BEGIN { in_fm = 0 }
    {
      sub(/\r$/, "", $0)
      if (NR == 1 && $0 == "---") { in_fm = 1; next }
      if (in_fm == 1) {
        if ($0 == "---") { exit }
        if ($0 ~ ("^" k ":[[:space:]]*")) {
          val = $0
          sub("^" k ":[[:space:]]*", "", val)
          print unquote(val)
          exit
        }
      }
    }
  ' "$file"
}

cmd_check() {
  local errors=0
  echo "🔍 Checking $REPO_ROOT ..."

  # 1. Required files
  local path
  for path in \
    "README.md" \
    "README.fr.md" \
    "LICENSE" \
    ".gitignore" \
    "global-gemini/AGENTS.md" \
    "global-gemini/config/rules/agent-discipline.md" \
    "global-gemini/config/rules/git-github.md" \
    "global-gemini/config/rules/supply-chain-safety.md" \
    "project-template/AGENTS.md" \
    "project-template/lefthook.yml" \
    "project-template/docs/DECISIONS.md" \
    "project-template/.github/dependabot.yml" \
    "project-template/.github/workflows/ci.yml" \
    "project-template/.github/workflows/security.yml" \
    "project-template/.agents/rules/code-conventions.md" \
    "project-template/.agents/rules/security-guardrails.md" \
    "project-template/.agents/rules/ui-rules.md"; do
    if [ ! -f "$REPO_ROOT/$path" ]; then
      echo "❌ Missing required file: $path"
      errors=1
    fi
  done

  # 2. Validate all rules (global + project)
  local rule_file trigger_val desc_val globs_val glob_ok
  local rule_count=0
  for rule_file in "$REPO_ROOT/global-gemini/config/rules/"*.md "$REPO_ROOT/project-template/.agents/rules/"*.md; do
    [ -f "$rule_file" ] || continue
    rule_count=$((rule_count + 1))
    trigger_val="$(extract_fm_value "$rule_file" "trigger")"
    desc_val="$(extract_fm_value "$rule_file" "description")"
    globs_val="$(extract_fm_value "$rule_file" "globs")"

    case "$trigger_val" in
      always_on|glob) ;;
      *)
        echo "❌ Invalid or missing 'trigger:' in $rule_file (got: '$trigger_val')"
        errors=1
        ;;
    esac

    if [ -z "$desc_val" ]; then
      echo "❌ Missing or empty 'description:' in $rule_file"
      errors=1
    fi

    if [ "$trigger_val" = "glob" ]; then
      if [ -z "$globs_val" ]; then
        echo "❌ Rule with 'trigger: glob' missing 'globs:' in $rule_file"
        errors=1
      else
        glob_ok="$(awk -v raw="$globs_val" '
          function trim(s) { sub(/^[[:space:]]+/, "", s); sub(/[[:space:]]+$/, "", s); return s }
          BEGIN {
            depth = 0; buf = ""; count = 0; bad = 0
            for (i = 1; i <= length(raw); i++) {
              ch = substr(raw, i, 1)
              if (ch == "{") { depth++; buf = buf ch }
              else if (ch == "}") { if (depth == 0) bad = 1; else depth--; buf = buf ch }
              else if (ch == "," && depth == 0) {
                item = trim(buf)
                if (length(item) == 0) bad = 1
                else count++
                buf = ""
              } else { buf = buf ch }
            }
            item = trim(buf)
            if (length(item) == 0 || depth != 0) bad = 1
            else count++
            if (bad == 0 && count > 0) print "OK"
            else print "BAD"
          }
        ')"
        if [ "$glob_ok" != "OK" ]; then
          echo "❌ Malformed 'globs:' in $rule_file: '$globs_val'"
          errors=1
        fi
      fi
    fi
  done

  # 3. Validate all skills in root skills/*/SKILL.md
  local skill_file parent_dir declared_name skill_desc
  local skill_count=0
  for skill_file in "$REPO_ROOT/skills/"*/SKILL.md; do
    [ -f "$skill_file" ] || continue
    skill_count=$((skill_count + 1))
    parent_dir="$(basename "$(dirname "$skill_file")")"
    declared_name="$(extract_fm_value "$skill_file" "name")"
    skill_desc="$(extract_fm_value "$skill_file" "description")"

    if [ "$declared_name" != "$parent_dir" ]; then
      echo "❌ Mismatched skill name in $skill_file: '$declared_name' (expected: '$parent_dir')"
      errors=1
    fi
    if [ -z "$skill_desc" ]; then
      echo "❌ Missing or empty 'description:' in $skill_file"
      errors=1
    fi
  done

  # 4. Expected counts
  if [ "$rule_count" -ne "$EXPECTED_RULES" ]; then
    echo "❌ Unexpected rule count: $rule_count (expected: $EXPECTED_RULES)"
    errors=1
  fi
  if [ "$skill_count" -ne "$EXPECTED_SKILLS" ]; then
    echo "❌ Unexpected skill count: $skill_count (expected: $EXPECTED_SKILLS)"
    errors=1
  fi

  # 5. YAML syntax validation for workflows, dependabot, and lefthook
  local yaml_rel
  for yaml_rel in \
    "project-template/.github/workflows/ci.yml" \
    "project-template/.github/workflows/security.yml" \
    "project-template/.github/dependabot.yml" \
    "project-template/lefthook.yml"; do
    if [ -f "$REPO_ROOT/$yaml_rel" ] && ! validate_yaml_file "$REPO_ROOT/$yaml_rel"; then
      echo "❌ Invalid YAML syntax: $yaml_rel"
      errors=1
    fi
  done

  # 6. Stray directories / legacy path checks
  if [ -e "$REPO_ROOT/project-template/.agents/skills" ]; then
    echo "❌ Legacy directory must not exist: project-template/.agents/skills/ (canonical source is skills/)"
    errors=1
  fi
  local extra_skills
  extra_skills="$(find "$REPO_ROOT" -name "SKILL.md" -not -path "$REPO_ROOT/skills/*/SKILL.md" || true)"
  if [ -n "$extra_skills" ]; then
    echo "❌ Unexpected SKILL.md outside skills/:"
    echo "$extra_skills"
    errors=1
  fi
  if [ -d "$REPO_ROOT/project-template/agent" ] || [ -d "$REPO_ROOT/project-template/agents" ] || [ -d "$REPO_ROOT/project-template/github" ]; then
    echo "❌ Use hidden directories '.agents/' and '.github/' in project-template/."
    errors=1
  fi
  if [ -d "$REPO_ROOT/global-gemini/.gemini" ]; then
    echo "❌ Stray nested directory detected: global-gemini/.gemini/"
    errors=1
  fi

  if [ "$errors" -eq 0 ]; then
    echo "✅ Everything is 100% valid ($rule_count rules, $skill_count skills)!"
  else
    exit 1
  fi
}

case "${1:-}" in
  global)
    shift
    cmd_global "$@"
    ;;
  init)
    shift
    cmd_init "$@"
    ;;
  check)
    cmd_check
    ;;
  -h|--help)
    usage
    ;;
  *)
    usage
    exit 1
    ;;
esac