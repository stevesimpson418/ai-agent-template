# Contributing to {{AGENT_NAME}}

## Branch Workflow

1. Create a feature branch from `main`: `feat/description`, `fix/description`, `chore/description`
2. Make changes
3. Commit with Conventional Commits format
4. Push (pre-push hook validates skill version bumps)
5. Open a PR to `main`
6. CI validates: markdown lint, commit lint, skill frontmatter, skill versions, tests
7. Merge to main triggers an automated release

## Commit Messages

Format: `type(scope): description`

**Types:** `feat`, `fix`, `refactor`, `test`, `docs`, `chore`, `style`, `perf`, `ci`, `build`

**Scopes:** {{SCOPES_LIST}}

**Rules:**

- Subject line max 72 characters
- Imperative mood: "add feature" not "added feature"
- No trailing period

**Examples:**

- `feat(skills): add new processing workflow`
- `fix(config): correct routing rule`
- `docs(schedules): update task prompt`

## Pre-commit Hooks

Lefthook runs automatically on commit and push:

- **Pre-commit:** markdownlint, SKILL.md frontmatter validation, manifest generation, .DS_Store guard
- **Commit-msg:** Conventional Commits format
- **Pre-push:** Skill version bump validation

## Skill Versioning

Each SKILL.md has a `version:` field in frontmatter (semver: X.Y.Z). If you change a skill's content, you must bump the version. The pre-push hook enforces this.

## Running Tests

```bash
pip install -r tests/requirements.txt
python -m pytest tests/ -v
```
