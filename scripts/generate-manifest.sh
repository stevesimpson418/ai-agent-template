#!/usr/bin/env bash
# Generates skills-manifest.json from SKILL.md frontmatter.
# Usage:
#   generate-manifest.sh          — write skills-manifest.json
#   generate-manifest.sh --check  — verify existing manifest is in sync (for CI)

set -euo pipefail

REPO_ROOT=$(git rev-parse --show-toplevel 2>/dev/null || pwd)
MANIFEST="$REPO_ROOT/skills-manifest.json"

# Read assistant name from existing manifest if present, otherwise derive from directory
if [ -f "$MANIFEST" ]; then
  ASSISTANT=$(python3 -c "import json; print(json.load(open('$MANIFEST'))['assistant'])" 2>/dev/null || basename "$REPO_ROOT")
else
  ASSISTANT=$(basename "$REPO_ROOT")
fi

# Build JSON
json='{'
json+="\"assistant\":\"$ASSISTANT\","
json+='"skills":{'

first=true
for skill_file in "$REPO_ROOT"/.claude/skills/*/SKILL.md; do
  [ -f "$skill_file" ] || continue

  fm=$(sed -n '/^---$/,/^---$/p' "$skill_file")
  name=$(echo "$fm" | grep -m1 '^name:' | sed 's/^name:[[:space:]]*//')
  version=$(echo "$fm" | grep -m1 '^version:' | sed 's/^version:[[:space:]]*//')
  rel_path=$(echo "$skill_file" | sed "s|$REPO_ROOT/||")

  [ -n "$name" ] && [ -n "$version" ] || continue

  if [ "$first" = true ]; then
    first=false
  else
    json+=','
  fi
  json+="\"$name\":{\"version\":\"$version\",\"path\":\"$rel_path\"}"
done

json+='}}'

# Pretty-print with python (available on macOS and most CI)
formatted=$(echo "$json" | python3 -m json.tool --sort-keys)

if [ "${1:-}" = "--check" ]; then
  if [ ! -f "$MANIFEST" ]; then
    echo "FAIL: skills-manifest.json does not exist. Run scripts/generate-manifest.sh"
    exit 1
  fi
  existing=$(python3 -m json.tool --sort-keys < "$MANIFEST")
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
  echo "$formatted" > "$MANIFEST"
  echo "Generated $MANIFEST"
fi
