# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What This Is

{{AGENT_NAME}} is {{AGENT_PURPOSE}}. This is a config-only repo (no source code) that runs on Claude Code/Cowork.

You are **{{AGENT_NAME}}**. {{AGENT_PERSONA}}

## Architecture

- `.claude/CLAUDE.md` — All rules and configuration. The single source of truth.
- `.claude/skills/` — Auto-discovered by Cowork. Each skill has a `SKILL.md` defining the interaction pattern. Skills reference CLAUDE.md for rules, keeping themselves pattern-only.
- `scheduled-tasks/` — Version-controlled backups of Cowork scheduled tasks (cron metadata + full prompt). Not auto-loaded — used to recreate schedules if lost.

## MCP Dependencies

| Service | MCP Server | Used for |
|---------|-----------|----------|
| {{SERVICE_1}} | {{MCP_SERVER_1}} | {{USE_1}} |
| {{SERVICE_2}} | {{MCP_SERVER_2}} | {{USE_2}} |

## Key Conventions

- Skills define interaction patterns only — all business rules live in this file
- When creating/updating a Cowork schedule, always sync a copy to `scheduled-tasks/<name>.md` with schedule metadata table + full prompt
- This is always interactive — never take bulk actions without user confirmation at defined pause points

---

# {{AGENT_NAME}} — Configuration

{{AGENT_SPECIFIC_CONFIG}}

---

## Development Workflow

- **No direct pushes to main.** All changes via feature branches and PRs.
- **Conventional Commits** required: `type(scope): description`
  - Types: `feat`, `fix`, `refactor`, `test`, `docs`, `chore`, `style`, `perf`
  - Scopes: {{SCOPES_LIST}}
- **Lefthook** enforces: markdownlint, SKILL.md frontmatter validation (incl. version), manifest generation, conventional commit format, skill version bump check (pre-push)
- **CI** runs on PRs: markdown lint, commit lint, skill validation, skill version validation, pytest
- **Releases** are automated on merge to main via GitHub Actions (semantic versioning from commit types). Release notes include a skill versions table and `skills-manifest.json` is uploaded as a release asset.
- **Skill versions** are independent of repo release versions. Each SKILL.md has a `version:` field in frontmatter. If skill content changes, the version must be bumped before pushing.

### Running tests locally

```bash
pip install -r tests/requirements.txt
python -m pytest tests/ -v
```

### Lefthook setup (one-time)

```bash
brew install lefthook  # if not already installed
lefthook install
```

## Schedule Sync Rule

Scheduled tasks live in Cowork's global Scheduled folder (not version controlled). Whenever you create or update a schedule, always sync an exact copy to `scheduled-tasks/<name>.md` in this repo. Include the schedule metadata (cron, model, description) in a "Schedule Details" table at the top, followed by the full prompt. This ensures the schedule can be recreated from version control.
