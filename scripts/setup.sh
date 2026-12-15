#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"

EXPECTED_RULES=6
EXPECTED_SKILLS=17
MAX_ALWAYS_ON_WORDS=1500
MANIFEST_REL=".agents/.agentic-dev-kit-manifest"

usage() {
  cat <<EOF
Usage: ./scripts/setup.sh <command> [options]

Commands:
  global [--claude] [--rules-only]
      Install global rules into ~/.gemini/ (and ~/.claude/rules/ if --claude is set)
      Use --rules-only to skip installing global-gemini/AGENTS.md (Golden Stack)

  init <project-path> [--target standard|claude|cursor|all] [--profile full|guardrails] [--skills <list|all|none>] [--with-hooks] [--dry-run]
      Initialize or update a project with rules, skills, memory templates, lefthook, and CI
      Default target: standard | Default profile: full

      Targets:
        standard  Antigravity, Codex CLI, OpenCode, GitHub Copilot, Z.ai / ZCode
                  (.agents/skills/, .agents/rules/, AGENTS.md, docs/DECISIONS.md, docs/memory/, CI, lefthook)
        claude    Includes standard + CLAUDE.md, .claude/skills -> ../.agents/skills, .claude/rules/*.md
        cursor    Includes standard + .cursor/rules/*.mdc
        all       Applies standard + claude + cursor

      Profiles:
        full        Installs all $EXPECTED_SKILLS skills + 3 project rules + memory/templates/hooks/CI
        guardrails  Installs 0 skills by default + 3 project rules + memory/templates/hooks/CI
                    (Ideal for mature projects already using global skills like Superpowers/Ponytail)

      Options:
        --skills <list|all|none>  Comma-separated skill names (e.g. --skills audit-skill,02-audit-security),
                                  'all', or 'none'
        --with-hooks              Install opt-in runtime PreToolUse guardrail (.agents/hooks/pre-tool-guard.sh)
        --dry-run                 Preview planned changes without modifying the target directory

  doctor <project-path>
      Diagnose an initialized project (missing kit files, unfilled placeholders, STATE.md cap, hooks, tools)

  check
      Validate repository integrity (rules, always-on word budget, skills, YAML/JSON syntax, hooks, no stray dirs)

Examples:
  ./scripts/setup.sh global
  ./scripts/setup.sh global --claude --rules-only
  ./scripts/setup.sh init ../my-saas --target all
  ./scripts/setup.sh init ../my-saas --target all --with-hooks --dry-run
  ./scripts/setup.sh init ../mature-app --profile guardrails --target all
  ./scripts/setup.sh init ../mature-app --profile guardrails --skills audit-skill,02-audit-security --target all
  ./scripts/setup.sh doctor ../my-saas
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

# Remove stale kit-managed paths from a previous manifest that match a given prefix
# and are not present in the new manifest file.
cleanup_stale_manifest_prefix() {
  local target="$1"
  local old_manifest="$2"
  local new_manifest="$3"
  local prefix="$4"
  local entry

  [ -f "$old_manifest" ] || return 0
  while IFS= read -r entry; do
    [ -n "$entry" ] || continue
    case "$entry" in
      "$prefix"*)
        if ! grep -Fxq "$entry" "$new_manifest"; then
          case "$entry" in
            .agents/skills/*|.agents/rules/*|.agents/hooks/*|.claude/rules/*|.cursor/rules/*)
              if [ -e "$target/$entry" ] || [ -L "$target/$entry" ]; then
                rm -rf "${target:?}/$entry"
                echo "🧹 Removed stale kit item: $entry"
              fi
              ;;
            .claude/skills)
              if [ -L "$target/.claude/skills" ]; then
                rm -f "$target/.claude/skills"
                echo "🧹 Removed stale kit symlink: .claude/skills"
              fi
              ;;
          esac
        fi
        ;;
    esac
  done < "$old_manifest"
}

# Preserve existing manifest entries for prefixes that were not managed in this run
# (e.g., running --target standard after --target all preserves .claude/.cursor manifest tracking).
carry_over_manifest_prefix() {
  local old_manifest="$1"
  local new_manifest="$2"
  local prefix="$3"
  local entry

  [ -f "$old_manifest" ] || return 0
  while IFS= read -r entry; do
    [ -n "$entry" ] || continue
    case "$entry" in
      "$prefix"*)
        if ! grep -Fxq "$entry" "$new_manifest"; then
          printf '%s\n' "$entry" >> "$new_manifest"
        fi
        ;;
    esac
  done < "$old_manifest"
}

cmd_global() {
  local install_claude=0
  local rules_only=0

  while [ "$#" -gt 0 ]; do
    case "$1" in
      --claude)
        install_claude=1
        shift
        ;;
      --rules-only)
        rules_only=1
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

  if [ "$rules_only" -eq 0 ]; then
    if [ -f "$dest/AGENTS.md" ]; then
      cp "$dest/AGENTS.md" "$dest/AGENTS.md.bak"
      echo "📦 Backup created: $dest/AGENTS.md.bak"
    fi
    cp "$REPO_ROOT/global-gemini/AGENTS.md" "$dest/AGENTS.md"
  fi

  cp "$REPO_ROOT/global-gemini/config/rules/"*.md "$dest/config/rules/"
  find "$dest/config/rules" -name ".DS_Store" -delete

  if [ "$rules_only" -eq 1 ]; then
    echo "✅ Global rules installed in $dest/config/rules (AGENTS.md skipped via --rules-only)"
  else
    echo "✅ Global rules and AGENTS.md installed in $dest"
  fi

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
    if [ "$rules_only" -eq 0 ]; then
      echo "ℹ️  Optional: review $REPO_ROOT/global-gemini/AGENTS.md if you also want Golden Stack guidance in ~/.claude/CLAUDE.md"
    fi
  fi

  check_tools
}

resolve_selected_skills() {
  local raw_skills="$1"
  local skill_dir skill_name

  if [ "$raw_skills" = "none" ] || [ -z "$raw_skills" ]; then
    return 0
  fi

  if [ "$raw_skills" = "all" ]; then
    for skill_dir in "$REPO_ROOT/skills/"*; do
      [ -d "$skill_dir" ] || continue
      [ -f "$skill_dir/SKILL.md" ] || continue
      basename "$skill_dir"
    done
    return 0
  fi

  awk -v raw="$raw_skills" 'BEGIN {
    n = split(raw, arr, ",")
    for (i = 1; i <= n; i++) {
      s = arr[i]
      gsub(/^[[:space:]]+|[[:space:]]+$/, "", s)
      if (length(s) > 0 && !(s in seen)) {
        seen[s] = 1
        print s
      }
    }
  }'
}

apply_standard_target() {
  local target="$1"
  local selected_skills="$2"
  local new_manifest="$3"
  local tpl="$REPO_ROOT/project-template"

  if [ ! -d "$REPO_ROOT/skills" ]; then
    echo "❌ Missing directory: $REPO_ROOT/skills"
    exit 1
  fi
  if [ ! -d "$tpl/.agents/rules" ]; then
    echo "❌ Missing directory: $tpl/.agents/rules"
    exit 1
  fi

  mkdir -p "$target/.agents/rules" "$target/.github/workflows" "$target/docs/memory" "$target/docs/sessions"

  local skill_count=0
  local skill_name
  if [ -n "$selected_skills" ]; then
    mkdir -p "$target/.agents/skills"
    while IFS= read -r skill_name; do
      [ -n "$skill_name" ] || continue
      mkdir -p "$target/.agents/skills/$skill_name"
      cp -R "$REPO_ROOT/skills/$skill_name/." "$target/.agents/skills/$skill_name/"
      printf '.agents/skills/%s\n' "$skill_name" >> "$new_manifest"
      skill_count=$((skill_count + 1))
    done <<EOF
$selected_skills
EOF
  fi

  local rule_count=0
  local rule_file base_name
  for rule_file in "$tpl/.agents/rules/"*.md; do
    [ -f "$rule_file" ] || continue
    base_name="$(basename "$rule_file")"
    cp "$rule_file" "$target/.agents/rules/$base_name"
    printf '.agents/rules/%s\n' "$base_name" >> "$new_manifest"
    rule_count=$((rule_count + 1))
  done

  find "$target/.agents" -name ".DS_Store" -delete
  echo "✅ .agents/ ($rule_count project rules + $skill_count skills) synced into $target"

  copy_if_missing "$tpl/AGENTS.md" "$target/AGENTS.md" "AGENTS.md"
  copy_if_missing "$tpl/docs/DECISIONS.md" "$target/docs/DECISIONS.md" "docs/DECISIONS.md"
  copy_if_missing "$tpl/docs/memory/STATE.md" "$target/docs/memory/STATE.md" "docs/memory/STATE.md"
  copy_if_missing "$tpl/docs/memory/LESSONS.md" "$target/docs/memory/LESSONS.md" "docs/memory/LESSONS.md"
  copy_if_missing "$tpl/docs/sessions/README.md" "$target/docs/sessions/README.md" "docs/sessions/README.md"
  copy_if_missing "$tpl/lefthook.yml" "$target/lefthook.yml" "lefthook.yml"
  if [ -f "$tpl/.github/dependabot.yml" ]; then
    copy_if_missing "$tpl/.github/dependabot.yml" "$target/.github/dependabot.yml" ".github/dependabot.yml"
  fi
  copy_if_missing "$tpl/.github/workflows/ci.yml" "$target/.github/workflows/ci.yml" ".github/workflows/ci.yml"
  if [ -f "$tpl/.github/workflows/security.yml" ]; then
    copy_if_missing "$tpl/.github/workflows/security.yml" "$target/.github/workflows/security.yml" ".github/workflows/security.yml"
  fi
}

apply_hooks_target() {
  local target="$1"
  local harness_target="$2"
  local new_manifest="$3"
  local tpl="$REPO_ROOT/project-template"

  mkdir -p "$target/.agents/hooks"
  cp "$tpl/.agents/hooks/pre-tool-guard.sh" "$target/.agents/hooks/pre-tool-guard.sh"
  chmod +x "$target/.agents/hooks/pre-tool-guard.sh"
  printf '.agents/hooks/pre-tool-guard.sh\n' >> "$new_manifest"
  echo "✅ Installed runtime guardrail hook: .agents/hooks/pre-tool-guard.sh"

  if [ "$harness_target" = "claude" ] || [ "$harness_target" = "all" ]; then
    mkdir -p "$target/.claude"
    copy_if_missing "$tpl/.claude/settings.hooks.example.json" "$target/.claude/settings.hooks.example.json" ".claude/settings.hooks.example.json"
    echo "ℹ️  To enable in Claude Code, merge .claude/settings.hooks.example.json into .claude/settings.json"
  fi
}

has_any_skills_in_target() {
  local target="$1"
  local d
  [ -d "$target/.agents/skills" ] || return 1
  for d in "$target/.agents/skills/"*; do
    [ -d "$d" ] && return 0
  done
  return 1
}

apply_claude_target() {
  local target="$1"
  local new_manifest="$2"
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
  elif has_any_skills_in_target "$target"; then
    ln -sfn "../.agents/skills" "$claude_skills"
    printf '.claude/skills\n' >> "$new_manifest"
    echo "✅ Linked: .claude/skills -> ../.agents/skills"
  else
    echo "ℹ️  Skipped .claude/skills symlink (no skills installed in .agents/skills/)"
  fi

  local rule_file base_name
  for rule_file in "$tpl/.agents/rules/"*.md; do
    [ -f "$rule_file" ] || continue
    base_name="$(basename "$rule_file")"
    convert_rule_file "claude" "$rule_file" "$claude_rules/$base_name"
    printf '.claude/rules/%s\n' "$base_name" >> "$new_manifest"
  done
  echo "✅ Generated Claude Code rules in .claude/rules/"
}

apply_cursor_target() {
  local target="$1"
  local new_manifest="$2"
  local tpl="$REPO_ROOT/project-template"
  local cursor_rules="$target/.cursor/rules"

  mkdir -p "$cursor_rules"

  local rule_file base_name stem
  for rule_file in "$tpl/.agents/rules/"*.md; do
    [ -f "$rule_file" ] || continue
    base_name="$(basename "$rule_file")"
    stem="${base_name%.md}"
    convert_rule_file "cursor" "$rule_file" "$cursor_rules/$stem.mdc"
    printf '.cursor/rules/%s.mdc\n' "$stem" >> "$new_manifest"
  done
  echo "✅ Generated Cursor rules in .cursor/rules/*.mdc"
}

cmd_init() {
  local raw_target=""
  local harness_target="standard"
  local profile="full"
  local skills_override=""
  local skills_explicit=0
  local with_hooks=0
  local dry_run=0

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
      --profile)
        if [ "$#" -lt 2 ] || [ -z "${2:-}" ]; then
          echo "❌ Missing value for --profile (expected: full|guardrails)"
          exit 1
        fi
        profile="$2"
        shift 2
        ;;
      --profile=*)
        profile="${1#--profile=}"
        shift
        ;;
      --skills)
        if [ "$#" -lt 2 ] || [ -z "${2:-}" ]; then
          echo "❌ Missing value for --skills (expected: <list>|all|none)"
          exit 1
        fi
        skills_override="$2"
        skills_explicit=1
        shift 2
        ;;
      --skills=*)
        skills_override="${1#--skills=}"
        skills_explicit=1
        shift
        ;;
      --with-hooks)
        with_hooks=1
        shift
        ;;
      --dry-run)
        dry_run=1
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

  case "$profile" in
    full|guardrails) ;;
    *)
      echo "❌ Invalid --profile '$profile' (expected: full or guardrails)"
      exit 1
      ;;
  esac

  local effective_skills_arg
  if [ "$skills_explicit" -eq 1 ]; then
    effective_skills_arg="$skills_override"
  elif [ "$profile" = "guardrails" ]; then
    effective_skills_arg="none"
  else
    effective_skills_arg="all"
  fi

  local selected_skills
  selected_skills="$(resolve_selected_skills "$effective_skills_arg")"

  # Validate all explicitly requested skills exist before modifying target
  local skill_name
  local selected_skill_count=0
  if [ -n "$selected_skills" ]; then
    while IFS= read -r skill_name; do
      [ -n "$skill_name" ] || continue
      if [ ! -f "$REPO_ROOT/skills/$skill_name/SKILL.md" ]; then
        echo "❌ Unknown skill '$skill_name' in --skills (not found under $REPO_ROOT/skills/)"
        exit 1
      fi
      selected_skill_count=$((selected_skill_count + 1))
    done <<EOF
$selected_skills
EOF
  fi

  local target
  target="$(cd "$raw_target" && pwd)"

  if [ "$dry_run" -eq 1 ]; then
    echo "🔍 [DRY-RUN] Planned actions for $target (no files will be modified):"
    echo "   - Profile: $profile | Target: $harness_target | Skills: $selected_skill_count | Runtime hooks: $with_hooks"
    echo "   - Sync 3 project rules into .agents/rules/ and $selected_skill_count skills into .agents/skills/"
    local tpl_file
    for tpl_file in \
      "AGENTS.md" \
      "docs/DECISIONS.md" \
      "docs/memory/STATE.md" \
      "docs/memory/LESSONS.md" \
      "docs/sessions/README.md" \
      "lefthook.yml" \
      ".github/dependabot.yml" \
      ".github/workflows/ci.yml" \
      ".github/workflows/security.yml"; do
      if [ -f "$target/$tpl_file" ]; then
        echo "   - Keep existing: $tpl_file"
      else
        echo "   - Create: $tpl_file"
      fi
    done
    if [ "$harness_target" = "claude" ] || [ "$harness_target" = "all" ]; then
      echo "   - Sync Claude Code bridge (CLAUDE.md, .claude/rules/*.md, .claude/skills symlink if skills installed)"
    fi
    if [ "$harness_target" = "cursor" ] || [ "$harness_target" = "all" ]; then
      echo "   - Sync Cursor bridge (.cursor/rules/*.mdc)"
    fi
    if [ "$with_hooks" -eq 1 ]; then
      echo "   - Install runtime guardrail hook: .agents/hooks/pre-tool-guard.sh"
      if [ "$harness_target" = "claude" ] || [ "$harness_target" = "all" ]; then
        echo "   - Create/keep: .claude/settings.hooks.example.json"
      fi
    fi
    return 0
  fi

  local old_manifest="$target/$MANIFEST_REL"
  local new_manifest_tmp
  new_manifest_tmp="$(mktemp)"
  trap 'rm -f "${new_manifest_tmp:-}"' EXIT

  apply_standard_target "$target" "$selected_skills" "$new_manifest_tmp"
  cleanup_stale_manifest_prefix "$target" "$old_manifest" "$new_manifest_tmp" ".agents/skills/"
  cleanup_stale_manifest_prefix "$target" "$old_manifest" "$new_manifest_tmp" ".agents/rules/"
  if [ -d "$target/.agents/skills" ]; then
    rmdir "$target/.agents/skills" 2>/dev/null || true
  fi

  if [ "$with_hooks" -eq 1 ]; then
    apply_hooks_target "$target" "$harness_target" "$new_manifest_tmp"
    cleanup_stale_manifest_prefix "$target" "$old_manifest" "$new_manifest_tmp" ".agents/hooks/"
  else
    carry_over_manifest_prefix "$old_manifest" "$new_manifest_tmp" ".agents/hooks/"
  fi

  case "$harness_target" in
    claude)
      apply_claude_target "$target" "$new_manifest_tmp"
      cleanup_stale_manifest_prefix "$target" "$old_manifest" "$new_manifest_tmp" ".claude/"
      carry_over_manifest_prefix "$old_manifest" "$new_manifest_tmp" ".cursor/"
      ;;
    cursor)
      apply_cursor_target "$target" "$new_manifest_tmp"
      cleanup_stale_manifest_prefix "$target" "$old_manifest" "$new_manifest_tmp" ".cursor/"
      carry_over_manifest_prefix "$old_manifest" "$new_manifest_tmp" ".claude/"
      ;;
    all)
      apply_claude_target "$target" "$new_manifest_tmp"
      apply_cursor_target "$target" "$new_manifest_tmp"
      cleanup_stale_manifest_prefix "$target" "$old_manifest" "$new_manifest_tmp" ".claude/"
      cleanup_stale_manifest_prefix "$target" "$old_manifest" "$new_manifest_tmp" ".cursor/"
      ;;
    standard)
      carry_over_manifest_prefix "$old_manifest" "$new_manifest_tmp" ".claude/"
      carry_over_manifest_prefix "$old_manifest" "$new_manifest_tmp" ".cursor/"
      ;;
  esac

  mv "$new_manifest_tmp" "$old_manifest"
  trap - EXIT

  # Activate Git hooks automatically if target is a Git repo and lefthook is available
  if [ -d "$target/.git" ] && command -v lefthook >/dev/null 2>&1; then
    (cd "$target" && lefthook install)
    echo "✅ Git hooks installed via lefthook"
  else
    echo "ℹ️  Remember to run 'lefthook install' inside $target after 'git init'."
  fi

  check_tools
  echo ""
  echo "🚀 Next steps in $target (profile: $profile, target: $harness_target):"
  echo "   1. Run '/bootstrap-project' (or manually customize AGENTS.md, docs/DECISIONS.md, and .github/dependabot.yml)"
  echo "   2. Verify setup anytime with: ./scripts/setup.sh doctor \"$target\""
  echo "   3. Open your project in your coding agent and start with '/resume' or '/new-feature'"
}

cmd_doctor() {
  local raw_target="${1:-}"
  if [ -z "$raw_target" ] || [ ! -d "$raw_target" ]; then
    echo "❌ Provide an existing project directory. Example: ./scripts/setup.sh doctor ../my-app"
    exit 1
  fi

  local target
  target="$(cd "$raw_target" && pwd)"
  local errors=0
  local warnings=0

  echo "🩺 Diagnosing agentic-dev-kit setup in $target ..."

  # 1. Core kit files
  local req_file
  for req_file in \
    "AGENTS.md" \
    "docs/DECISIONS.md" \
    "docs/memory/STATE.md" \
    "docs/memory/LESSONS.md" \
    "lefthook.yml" \
    "$MANIFEST_REL"; do
    if [ -f "$target/$req_file" ]; then
      echo "✅ Present: $req_file"
    else
      echo "❌ Missing: $req_file"
      errors=1
    fi
  done

  if [ -d "$target/.agents/rules" ] && [ -n "$(find "$target/.agents/rules" -maxdepth 1 -name '*.md' -print -quit 2>/dev/null)" ]; then
    echo "✅ Project rules detected in .agents/rules/"
  else
    echo "❌ Missing project rules in .agents/rules/"
    errors=1
  fi

  # 2. Check for unfilled template placeholders
  if [ -f "$target/AGENTS.md" ] && grep -qE '\[PROJECT_NAME\]|\[e\.g\.,' "$target/AGENTS.md"; then
    echo "⚠️  AGENTS.md still contains template placeholders — run '/bootstrap-project' to auto-fill it"
    warnings=$((warnings + 1))
  fi
  if [ -f "$target/docs/DECISIONS.md" ] && grep -qE 'template example — replace me|\[e\.g\.,' "$target/docs/DECISIONS.md"; then
    echo "⚠️  docs/DECISIONS.md still contains the template ADR-001 — customize it or run '/bootstrap-project'"
    warnings=$((warnings + 1))
  fi

  # 3. Check working memory length cap (prevents context rot)
  if [ -f "$target/docs/memory/STATE.md" ]; then
    local state_lines
    state_lines="$(wc -l < "$target/docs/memory/STATE.md" | tr -d ' ')"
    if [ "$state_lines" -gt 120 ]; then
      echo "⚠️  docs/memory/STATE.md has $state_lines lines (recommended cap: <= 100) — compact it via '/wrap-up'"
      warnings=$((warnings + 1))
    else
      echo "✅ docs/memory/STATE.md size healthy ($state_lines lines)"
    fi
  fi

  # 4. Check Git hooks activation
  if [ -d "$target/.git" ]; then
    if [ -f "$target/.git/hooks/pre-commit" ]; then
      echo "✅ Git pre-commit hook active"
    else
      echo "⚠️  Git repository detected but pre-commit hook not installed — run 'lefthook install' in $target"
      warnings=$((warnings + 1))
    fi
  else
    echo "ℹ️  Not a Git repository yet (run 'git init && lefthook install' when ready)"
  fi

  # 5. Check Obsidian local hygiene if .obsidian exists
  if [ -d "$target/.obsidian" ] || [ -d "$target/docs/.obsidian" ]; then
    if [ ! -f "$target/.gitignore" ] || ! grep -q '\.obsidian' "$target/.gitignore"; then
      echo "⚠️  Obsidian config detected but '.obsidian/' is not in .gitignore"
      warnings=$((warnings + 1))
    fi
  fi

  check_tools

  if [ "$errors" -gt 0 ]; then
    echo "❌ Doctor found blocking issues (re-run './scripts/setup.sh init \"$target\"' to repair)."
    exit 1
  elif [ "$warnings" -gt 0 ]; then
    echo "⚠️  Doctor passed with $warnings warning(s)."
  else
    echo "✅ Project setup is healthy!"
  fi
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

validate_json_file() {
  local json_file="$1"
  if command -v ruby >/dev/null 2>&1; then
    if ! ruby -EUTF-8 -rjson -e 'JSON.parse(File.read(ARGV[0], encoding: "UTF-8"))' "$json_file" >/dev/null 2>&1; then
      return 1
    fi
    return 0
  elif command -v python3 >/dev/null 2>&1; then
    if ! python3 -c 'import sys, json; json.load(open(sys.argv[1], encoding="utf-8"))' "$json_file" >/dev/null 2>&1; then
      return 1
    fi
    return 0
  else
    echo "⚠️  No JSON parser found (ruby or python3) to validate: $json_file"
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
    ".github/dependabot.yml" \
    ".github/workflows/ci.yml" \
    "global-gemini/AGENTS.md" \
    "global-gemini/config/rules/agent-discipline.md" \
    "global-gemini/config/rules/git-github.md" \
    "global-gemini/config/rules/supply-chain-safety.md" \
    "project-template/AGENTS.md" \
    "project-template/lefthook.yml" \
    "project-template/docs/DECISIONS.md" \
    "project-template/docs/memory/STATE.md" \
    "project-template/docs/memory/LESSONS.md" \
    "project-template/docs/sessions/README.md" \
    "project-template/.agents/hooks/pre-tool-guard.sh" \
    "project-template/.claude/settings.hooks.example.json" \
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

  # 2. Validate all rules (global + project) and cumulative always_on word budget
  local rule_file trigger_val desc_val globs_val glob_ok file_words
  local rule_count=0
  local always_on_words=0
  for rule_file in "$REPO_ROOT/global-gemini/config/rules/"*.md "$REPO_ROOT/project-template/.agents/rules/"*.md; do
    [ -f "$rule_file" ] || continue
    rule_count=$((rule_count + 1))
    trigger_val="$(extract_fm_value "$rule_file" "trigger")"
    desc_val="$(extract_fm_value "$rule_file" "description")"
    globs_val="$(extract_fm_value "$rule_file" "globs")"

    case "$trigger_val" in
      always_on)
        file_words="$(wc -w < "$rule_file" | tr -d ' ')"
        always_on_words=$((always_on_words + file_words))
        ;;
      glob) ;;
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

  if [ "$always_on_words" -gt "$MAX_ALWAYS_ON_WORDS" ]; then
    echo "❌ Always-on rules word budget exceeded: $always_on_words words (max: $MAX_ALWAYS_ON_WORDS)"
    errors=1
  fi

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

  # 5. YAML, JSON & hook script syntax validation
  local yaml_rel
  for yaml_rel in \
    ".github/workflows/ci.yml" \
    ".github/dependabot.yml" \
    "project-template/.github/workflows/ci.yml" \
    "project-template/.github/workflows/security.yml" \
    "project-template/.github/dependabot.yml" \
    "project-template/lefthook.yml"; do
    if [ -f "$REPO_ROOT/$yaml_rel" ] && ! validate_yaml_file "$REPO_ROOT/$yaml_rel"; then
      echo "❌ Invalid YAML syntax: $yaml_rel"
      errors=1
    fi
  done

  if [ -f "$REPO_ROOT/project-template/.claude/settings.hooks.example.json" ] && \
     ! validate_json_file "$REPO_ROOT/project-template/.claude/settings.hooks.example.json"; then
    echo "❌ Invalid JSON syntax: project-template/.claude/settings.hooks.example.json"
    errors=1
  fi

  if [ -f "$REPO_ROOT/project-template/.agents/hooks/pre-tool-guard.sh" ] && \
     ! bash -n "$REPO_ROOT/project-template/.agents/hooks/pre-tool-guard.sh"; then
    echo "❌ Invalid Bash syntax: project-template/.agents/hooks/pre-tool-guard.sh"
    errors=1
  fi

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
    echo "✅ Everything is 100% valid ($rule_count rules, $always_on_words/$MAX_ALWAYS_ON_WORDS always-on words, $skill_count skills)!"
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
  doctor)
    shift
    cmd_doctor "$@"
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