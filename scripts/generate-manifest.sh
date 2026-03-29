#!/usr/bin/env bash
# Generates skills-manifest.json from SKILL.md frontmatter.
# Uses skills-ref read-properties if available, falls back to grep/awk.
# Usage:
#   generate-manifest.sh          — write skills-manifest.json
#   generate-manifest.sh --check  — verify existing manifest is in sync (for CI)

set -euo pipefail

REPO_ROOT=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
MANIFEST="$REPO_ROOT/skills-manifest.json"

# Extract metadata.version from SKILL.md frontmatter
extract_version() {
  local file="$1"
  sed -n '/^---$/,/^---$/p' "$file" | awk '
    /^metadata:/ { in_meta=1; next }
    in_meta && /^  version:/ { gsub(/^  version:[[:space:]]*/, ""); gsub(/"/, ""); print; exit }
    in_meta && /^[^ ]/ { exit }
  '
}

# Extract name from SKILL.md frontmatter
extract_name() {
  local file="$1"
  sed -n '/^---$/,/^---$/p' "$file" | grep -m1 '^name:' | sed 's/^name:[[:space:]]*//'
}

# Build JSON
json='{"skills":{'

first=true
for skill_file in "$REPO_ROOT"/.claude/skills/*/SKILL.md; do
  [ -f "$skill_file" ] || continue

  name=$(extract_name "$skill_file")
  version=$(extract_version "$skill_file")
  rel_path="${skill_file#"$REPO_ROOT"/}"

  [ -n "$name" ] || continue

  if [ "$first" = true ]; then
    first=false
  else
    json+=','
  fi
  json+="\"$name\":{\"version\":\"${version:-0}\",\"path\":\"$rel_path\"}"
done

json+='}}'

# Pretty-print with python
formatted=$(echo "$json" | python3 -m json.tool --sort-keys)

if [ "${1:-}" = "--check" ]; then
  if [ ! -f "$MANIFEST" ]; then
    echo "FAIL: skills-manifest.json does not exist. Run scripts/generate-manifest.sh"
    exit 1
  fi
  existing=$(python3 -m json.tool --sort-keys <"$MANIFEST")
  if [ "$formatted" != "$existing" ]; then
    echo "FAIL: skills-manifest.json is out of sync."
    echo "Expected:"
    echo "$formatted"
    echo ""
    echo "Got:"
    echo "$existing"
    echo ""
    echo "Run: scripts/generate-manifest.sh && git add skills-manifest.json"
    exit 1
  fi
  echo "OK: skills-manifest.json is in sync"
else
  echo "$formatted" >"$MANIFEST"
  echo "Generated $MANIFEST"
fi
