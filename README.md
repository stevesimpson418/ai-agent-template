# {{AGENT_NAME}}

{{AGENT_PURPOSE}}

## Skills

| Skill | Version | Description |
|-------|---------|-------------|
| *None yet* | — | Create skills in `.claude/skills/` |

## Quick Start

```bash
# Clone this template and rename
gh repo create my-agent --template ai-agent-template --private --clone

# Install dependencies
brew install lefthook           # git hooks
uv tool install skills-ref      # Agent Skills validation CLI (agentskills.io)

# Activate hooks
lefthook install
```

## Creating a Skill

```bash
mkdir -p .claude/skills/my-skill
```

Create `.claude/skills/my-skill/SKILL.md`:

```yaml
---
name: my-skill
description: What it does and when to use it.
metadata:
  version: 1
disable-model-invocation: true
---

Your skill instructions here.
```

Validate: `agentskills validate .claude/skills/my-skill/`

## Evals

Skills can include test cases for iterative development:

```
.claude/skills/my-skill/
├── SKILL.md
├── evals/evals.json        # Test cases and assertions
└── test_files/             # Input files for evals
```

Run evals via `/example-skills:skill-creator`. Eval workspaces (`*-workspace/`) are gitignored.

## Development

```bash
lefthook run pre-commit       # Lint + validate locally
lefthook run pre-push         # Version bump check
scripts/generate-manifest.sh  # Regenerate skills-manifest.json
```

All changes go through feature branches and PRs. Conventional Commits required (`type(scope): description`).

## Releases

Automated on merge to main via GitHub Actions. Semantic versioning from commit types. Release notes include a skill versions table.

## Standards

- Follows [Agent Skills open standard](https://agentskills.io/specification)
- See `.claude/CLAUDE.md` for repo conventions
