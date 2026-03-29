# Contributing to {{AGENT_NAME}}

## Branch Workflow

1. Create a feature branch from `main`: `feat/description`, `fix/description`, `chore/description`
2. Make changes
3. Commit with Conventional Commits format
4. Push (pre-push hook validates skill version bumps)
5. Open a PR to `main`
6. CI validates: markdown lint, shell lint, commit lint, skill validation, version bumps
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
- `chore(scripts): update manifest generation`

## Pre-commit Hooks

Lefthook runs automatically on commit and push:

- **Pre-commit:** markdownlint, `agentskills validate`, shellcheck, shfmt, manifest generation, .DS_Store guard
- **Commit-msg:** Conventional Commits format
- **Pre-push:** Skill version bump validation

## Skill Versioning

Each SKILL.md carries `metadata.version` as an integer. If you change a skill's content, bump the version. The pre-push hook enforces this.

```yaml
metadata:
  version: 2  # was 1, bumped because content changed
```
