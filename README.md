# {{AGENT_NAME}}

{{AGENT_PURPOSE}}

## Skills

| Skill         | Version | Description                                        |
|---------------|---------|-----------------------------------------------------|
| skill-manager | 1.0.0   | Skill version management — check, compare, update  |

## Scheduled Tasks

*No scheduled tasks configured yet. Run `/bootstrap-ai-agent` to set up.*

## MCP Dependencies

*No MCP dependencies configured yet. Run `/bootstrap-ai-agent` to set up.*

## Development

```bash
# One-time setup
brew install lefthook
lefthook install

# Run tests
pip install -r tests/requirements.txt
python -m pytest tests/ -v

# Lint
lefthook run pre-commit
```

All changes go through feature branches and PRs. Conventional Commits required.

## Releases

Automated on merge to main via GitHub Actions. Semantic versioning from commit types. Release notes include a skill versions table and `skills-manifest.json` as a downloadable asset.
