#!/usr/bin/env bash
# Pre-push hook: validates that any SKILL.md with content changes also has a version bump.
# Version is stored as metadata.version (integer) per the Agent Skills spec.
# Usage: validate-skill-versions.sh
# Exit 1 if a skill changed without a version bump.

set -euo pipefail

# shellcheck disable=SC1083 # @{u} is git syntax, not a shell brace expansion
REMOTE_BRANCH=$(git rev-parse --abbrev-ref --symbolic-full-name @{u} 2>/dev/null || echo "origin/main")

# Extract metadata.version from a SKILL.md file or stream
# Looks for "version:" indented under "metadata:" in the YAML frontmatter
extract_version() {
  sed -n '/^---$/,/^---$/p' | awk '
    /^metadata:/ { in_meta=1; next }
    in_meta && /^  version:/ { gsub(/^  version:[[:space:]]*/, ""); gsub(/"/, ""); print; exit }
    in_meta && /^[^ ]/ { exit }
  '
}

# Strip the metadata.version line for content-only comparison
strip_version() {
  sed '/^  version:/d'
}

failed=0

for skill_file in .claude/skills/*/SKILL.md; do
  [ -f "$skill_file" ] || continue

  # Check if this file differs from remote
  if ! git diff "$REMOTE_BRANCH" -- "$skill_file" 2>/dev/null | grep -q '^[+-]'; then
    continue
  fi

  local_version=$(extract_version <"$skill_file")
  remote_version=$(git show "$REMOTE_BRANCH:$skill_file" 2>/dev/null | extract_version || echo "")

  # New file (no remote version) is fine
  if [ -z "$remote_version" ]; then
    echo "OK: $skill_file is new (version $local_version)"
    continue
  fi

  # Strip version lines and compare content only
  local_content=$(strip_version <"$skill_file")
  remote_content=$(git show "$REMOTE_BRANCH:$skill_file" 2>/dev/null | strip_version || echo "")

  if [ "$local_content" != "$remote_content" ] && [ "$local_version" = "$remote_version" ]; then
    echo "FAIL: $skill_file content changed but version not bumped (still $local_version)"
    echo "  Bump metadata.version in the frontmatter before pushing."
    failed=1
  elif [ "$local_version" != "$remote_version" ]; then
    echo "OK: $skill_file version bumped ($remote_version → $local_version)"
  fi
done

if [ "$failed" -eq 1 ]; then
  exit 1
fi
