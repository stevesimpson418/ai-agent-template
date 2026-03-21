#!/usr/bin/env bash
# Pre-push hook: validates that any SKILL.md with content changes also has a version bump.
# Compares local SKILL.md files against the remote tracking branch.
# Usage: validate-skill-versions.sh
# Exit 1 if a skill changed without a version bump.

set -euo pipefail

REMOTE_BRANCH=$(git rev-parse --abbrev-ref --symbolic-full-name @{u} 2>/dev/null || echo "origin/main")

failed=0

for skill_file in .claude/skills/*/SKILL.md; do
  [ -f "$skill_file" ] || continue

  # Check if this file differs from remote
  if ! git diff "$REMOTE_BRANCH" -- "$skill_file" 2>/dev/null | grep -q '^[+-]'; then
    continue
  fi

  # Extract versions from both sides
  local_version=$(sed -n '/^---$/,/^---$/p' "$skill_file" | grep -m1 '^version:' | sed 's/^version:[[:space:]]*//')
  remote_version=$(git show "$REMOTE_BRANCH:$skill_file" 2>/dev/null | sed -n '/^---$/,/^---$/p' | grep -m1 '^version:' | sed 's/^version:[[:space:]]*//' || echo "")

  # If the file is new (no remote version), that's fine
  if [ -z "$remote_version" ]; then
    echo "OK: $skill_file is new (version $local_version)"
    continue
  fi

  # Strip the version lines and compare content only
  local_content=$(sed '/^version:/d' "$skill_file")
  remote_content=$(git show "$REMOTE_BRANCH:$skill_file" 2>/dev/null | sed '/^version:/d' || echo "")

  if [ "$local_content" != "$remote_content" ] && [ "$local_version" = "$remote_version" ]; then
    echo "FAIL: $skill_file content changed but version not bumped (still $local_version)"
    echo "  Bump the version in the frontmatter before pushing."
    failed=1
  elif [ "$local_version" != "$remote_version" ]; then
    echo "OK: $skill_file version bumped ($remote_version → $local_version)"
  fi
done

if [ "$failed" -eq 1 ]; then
  exit 1
fi
