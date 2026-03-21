"""Shared fixtures for tests."""
from pathlib import Path

import pytest

REPO_ROOT = Path(__file__).parent.parent
SKILLS_DIR = REPO_ROOT / ".claude" / "skills"
FIXTURES_DIR = Path(__file__).parent / "fixtures"


@pytest.fixture
def repo_root():
    return REPO_ROOT


@pytest.fixture
def skills_dir():
    return SKILLS_DIR


@pytest.fixture
def fixtures_dir():
    return FIXTURES_DIR
