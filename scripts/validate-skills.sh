#!/usr/bin/env bash
# Validates skill directories using the Agent Skills spec (agentskills validate).
# Handles Claude Code extension fields (disable-model-invocation, argument-hint, etc.)
# that are valid in Claude Code but not part of the open standard.
#
# Usage: validate-skills.sh <skill-dir> [skill-dir2 ...]
#        validate-skills.sh --all   (validates all skills in .claude/skills/)

set -euo pipefail

# Claude Code extension fields not in the Agent Skills spec
CLAUDE_EXTENSIONS="disable-model-invocation|argument-hint|user-invocable|model|effort|context|agent|hooks|paths|shell"

validate_skill() {
  local skill_dir="$1"
  local skill_file="$skill_dir/SKILL.md"

  [ -f "$skill_file" ] || {
    echo "SKIP: $skill_file not found"
    return 0
  }

  # Create a temp copy with Claude Code extensions stripped from frontmatter
  local tmp_dir
  tmp_dir=$(mktemp -d)
  local tmp_skill
  tmp_skill="$tmp_dir/$(basename "$skill_dir")"
  mkdir -p "$tmp_skill"

  # Strip Claude Code extension fields from frontmatter, keep everything else
  awk -v exts="$CLAUDE_EXTENSIONS" '
    BEGIN { in_fm=0; fm_count=0; split(exts, ext_arr, "|") }
    /^---$/ { fm_count++; in_fm=(fm_count==1); print; next }
    in_fm {
      skip=0
      for (i in ext_arr) {
        if ($0 ~ "^" ext_arr[i] ":") { skip=1; break }
      }
      if (!skip) print
      next
    }
    { print }
  ' "$skill_file" >"$tmp_skill/SKILL.md"

  # Run agentskills validate on the cleaned copy
  if agentskills validate "$tmp_skill" 2>&1; then
    echo "OK: $skill_dir"
  else
    echo "FAIL: $skill_dir"
    rm -rf "$tmp_dir"
    return 1
  fi

  rm -rf "$tmp_dir"
  return 0
}

# Handle --all flag
if [ "${1:-}" = "--all" ]; then
  REPO_ROOT=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
  found=0
  failed=0
  for skill_dir in "$REPO_ROOT"/.claude/skills/*/; do
    [ -f "$skill_dir/SKILL.md" ] || continue
    found=1
    validate_skill "$skill_dir" || failed=1
  done
  if [ "$found" -eq 0 ]; then
    echo "No skills found — skipping"
  fi
  [ "$failed" -eq 0 ] || exit 1
  exit 0
fi

# Validate specific directories
failed=0
for skill_dir in "$@"; do
  validate_skill "$skill_dir" || failed=1
done
[ "$failed" -eq 0 ] || exit 1
