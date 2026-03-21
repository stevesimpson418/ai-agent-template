#!/usr/bin/env bash
# Validates SKILL.md frontmatter has required fields: name, version (valid semver), description.
# Usage: validate-skill-frontmatter.sh <file1> [file2 ...]
# Exit 1 on first failure.

set -euo pipefail

SEMVER_RE='^[0-9]+\.[0-9]+\.[0-9]+$'

for f in "$@"; do
  [ -f "$f" ] || { echo "SKIP: $f not found"; continue; }

  head -1 "$f" | grep -q '^---$' || { echo "FAIL: $f missing YAML frontmatter (no opening ---)"; exit 1; }

  # Extract frontmatter (between first and second ---)
  fm=$(sed -n '2,/^---$/p' "$f" | sed '$d')

  name=$(echo "$fm" | grep -m1 '^name:' | sed 's/^name:[[:space:]]*//' || true)
  version=$(echo "$fm" | grep -m1 '^version:' | sed 's/^version:[[:space:]]*//' || true)
  desc=$(echo "$fm" | grep -m1 '^description:' || true)

  [ -n "$name" ] || { echo "FAIL: $f missing 'name' in frontmatter"; exit 1; }
  [ -n "$version" ] || { echo "FAIL: $f missing 'version' in frontmatter"; exit 1; }
  [ -n "$desc" ] || { echo "FAIL: $f missing 'description' in frontmatter"; exit 1; }

  echo "$version" | grep -qE "$SEMVER_RE" || {
    echo "FAIL: $f has invalid version '$version' (expected semver: X.Y.Z)"
    exit 1
  }

  echo "OK: $f (name=$name, version=$version)"
done
