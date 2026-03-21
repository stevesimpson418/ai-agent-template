"""Universal skill structure validation tests.

These tests validate conventions that apply to every AI agent repo.
Agent-specific tests should be added in separate test files.
"""
import json
import re
import subprocess
from pathlib import Path

import pytest

REPO_ROOT = Path(__file__).parent.parent
SKILLS_DIR = REPO_ROOT / ".claude" / "skills"
MANIFEST_PATH = REPO_ROOT / "skills-manifest.json"
SEMVER_RE = re.compile(r"^\d+\.\d+\.\d+$")


def test_claude_md_exists():
    """CLAUDE.md must exist as the agent's source of truth."""
    claude_md = REPO_ROOT / ".claude" / "CLAUDE.md"
    assert claude_md.exists(), "Missing .claude/CLAUDE.md"


def test_all_skills_have_frontmatter():
    """Every SKILL.md must have name, version, and description in frontmatter."""
    for skill_file in SKILLS_DIR.glob("*/SKILL.md"):
        content = skill_file.read_text()
        assert content.startswith("---"), f"{skill_file} missing YAML frontmatter"

        # Extract frontmatter
        parts = content.split("---", 2)
        assert len(parts) >= 3, f"{skill_file} malformed frontmatter"
        fm = parts[1]

        assert re.search(r"^name:", fm, re.MULTILINE), f"{skill_file} missing 'name'"
        assert re.search(r"^version:", fm, re.MULTILINE), f"{skill_file} missing 'version'"
        assert re.search(r"^description:", fm, re.MULTILINE), f"{skill_file} missing 'description'"


def test_skill_names_match_directories():
    """Skill name in frontmatter must match the containing directory name."""
    for skill_file in SKILLS_DIR.glob("*/SKILL.md"):
        content = skill_file.read_text()
        parts = content.split("---", 2)
        if len(parts) < 3:
            continue
        fm = parts[1]

        match = re.search(r"^name:\s*(.+)$", fm, re.MULTILINE)
        if match:
            name = match.group(1).strip()
            dir_name = skill_file.parent.name
            assert name == dir_name, (
                f"{skill_file}: name '{name}' doesn't match directory '{dir_name}'"
            )


def test_skills_have_valid_version():
    """Skill version must be valid semver (X.Y.Z)."""
    for skill_file in SKILLS_DIR.glob("*/SKILL.md"):
        content = skill_file.read_text()
        parts = content.split("---", 2)
        if len(parts) < 3:
            continue
        fm = parts[1]

        match = re.search(r"^version:\s*(.+)$", fm, re.MULTILINE)
        assert match, f"{skill_file} missing version"
        version = match.group(1).strip()
        assert SEMVER_RE.match(version), (
            f"{skill_file}: version '{version}' is not valid semver (expected X.Y.Z)"
        )


def test_manifest_exists():
    """skills-manifest.json must exist."""
    assert MANIFEST_PATH.exists(), "Missing skills-manifest.json"


def test_manifest_valid_json():
    """skills-manifest.json must be valid JSON with expected structure."""
    data = json.loads(MANIFEST_PATH.read_text())
    assert "assistant" in data, "Manifest missing 'assistant' field"
    assert "skills" in data, "Manifest missing 'skills' field"
    assert isinstance(data["skills"], dict), "Manifest 'skills' must be an object"


def test_manifest_in_sync():
    """skills-manifest.json must match the current SKILL.md frontmatter."""
    result = subprocess.run(
        ["scripts/generate-manifest.sh", "--check"],
        capture_output=True,
        text=True,
        cwd=REPO_ROOT,
    )
    assert result.returncode == 0, f"Manifest out of sync: {result.stdout}\n{result.stderr}"


def test_scheduled_tasks_have_metadata():
    """Scheduled task files should contain cron metadata."""
    tasks_dir = REPO_ROOT / "scheduled-tasks"
    for task_file in tasks_dir.glob("*.md"):
        content = task_file.read_text()
        has_cron = re.search(r"[Cc]ron|[Ss]chedule", content)
        assert has_cron, f"{task_file} missing schedule/cron metadata"
