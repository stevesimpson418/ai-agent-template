---
name: bootstrap-agent
version: 1.0.0
description: |
  One-time interactive bootstrap wizard for setting up a new AI agent from the template.
  Trigger when: "bootstrap", "set up this agent", "initialise this agent", "/bootstrap-ai-agent".
  This skill should only run once — it configures the repo for a specific agent.
  Do NOT trigger for: general questions about the template or how agents work.
---

# Bootstrap Agent

One-time interactive wizard that configures this template repo into a working AI agent. After running, the repo will have a complete CLAUDE.md, GitHub repo, CI/CD, and skill-manager configured.

---

## Workflow

### Before Starting

Confirm with Steve: "This will configure the template into a new AI agent repo. It's a one-time process — ready to go?"

### Step 1: Identity

Ask Steve these questions one at a time:

1. **Agent name** — Single word, lowercase (e.g., "eve", "chad", "eddie"). This becomes the repo name (`{name}-ai`) and the agent's identity.
1. **Purpose** — One sentence describing what this agent does (e.g., "Steve's AI personal assistant managing email, tasks, and calendar through interactive GTD workflows").
1. **Persona** — How should the agent talk? What's the tone? (e.g., "Casual and warm. Talk directly to Steve, second person. You're working with him, not generating reports for him.")

### Step 2: MCP Dependencies

Present the known MCP servers and ask which ones this agent needs:

| MCP Server | Provides | Example Use |
|------------|----------|-------------|
| `gtd-mcp-server` | Todoist + Gmail | Task management, email processing |
| Google Calendar MCP | Calendar CRUD | Event management, scheduling |
| Notion MCP | Notion pages/databases | Data storage, logging |
| `claude-in-chrome` | Browser automation | Web interaction, form filling |

Ask:

- "Which of these does your agent need?"
- "Are there any other MCP servers not listed here?"

Build the MCP table for CLAUDE.md from the answers.

### Step 3: Data Storage

Ask Steve:

- "Does this agent need to store data files?" (like chad's workout JSON, or eddie's session records)
- If yes: "What format? (JSON, markdown, other) What directory should they live in?"
- "Does this agent need an inputs directory?" (for files Steve drops in, like eve's rota PDFs)

Create any needed directories and update `.gitignore` accordingly.

### Step 4: Scheduled Tasks

Ask Steve:

- "Will this agent have any scheduled tasks (cron jobs in Cowork)?"
- If yes, for each task gather:
  - Name (kebab-case, e.g., `daily-morning-scan`)
  - Cron expression (e.g., `0 10 * * 1-5` for weekdays at 10:00)
  - Model (default: Claude Sonnet for scheduled tasks)
  - Brief description of what it does

Create placeholder files in `scheduled-tasks/` with metadata tables.

### Step 5: Commit Scopes

Present the default scopes: `skills`, `config`, `schedules`, `ci`, `docs`, `tests`

Ask: "Does this agent need any additional commit scopes?" (e.g., eddie added `profiles`, `roadmap`, `prep`, `debrief`, `bootstrap`; chad might add `data`)

### Step 6: Agent Configuration

Ask Steve:

- "What business rules, categories, or domain-specific configuration should go in the CLAUDE.md?"
- "This is the heart of the agent — it's where all the rules and logic live. We can flesh this out now or leave placeholders and iterate later."

If Steve wants to do it now, help build out the configuration section. If not, leave clear `<!-- TODO: -->` markers.

### Step 7: Generate Files

Replace all `{{placeholders}}` across the repo:

**Files to update:**

- `.claude/CLAUDE.md` — Replace `{{AGENT_NAME}}`, `{{AGENT_PURPOSE}}`, `{{AGENT_PERSONA}}`, `{{MCP_TABLE}}`, `{{SCOPES_LIST}}`, `{{AGENT_SPECIFIC_CONFIG}}`
- `.claude/skills/skill-manager/SKILL.md` — Replace `{{REPO_NAME}}` with `{name}-ai`
- `.commitlintrc.json` — Add any extra scopes from Step 5
- `README.md` — Replace `{{AGENT_NAME}}`, `{{AGENT_PURPOSE}}`, `{{SKILL_ROWS}}`, `{{TASK_ROWS}}`, `{{MCP_ROWS}}`
- `CONTRIBUTING.md` — Replace `{{AGENT_NAME}}`, `{{SCOPES_LIST}}`
- `skills-manifest.json` — Regenerate with `scripts/generate-manifest.sh`

After replacing placeholders, remove this bootstrap-agent skill directory (`.claude/skills/bootstrap-agent/`) — it's no longer needed and shouldn't ship with the agent.

Regenerate the manifest: `scripts/generate-manifest.sh`

### Step 8: Git and GitHub

Run these commands (confirm with Steve before executing):

```bash
git init
git branch -m main
lefthook install
git add .
git commit -m "feat: bootstrap {name}-ai agent"
gh repo create stevesimpson418/{name}-ai --private --source=. --push
```

Present the repo URL when done.

### Completion

Summarise what was created:

- Agent name and purpose
- Skills installed (skill-manager + any created during setup)
- Scheduled tasks configured
- MCP dependencies
- GitHub repo URL
- Next steps: "Add your first skill, flesh out the CLAUDE.md config, or set up scheduled tasks in Cowork"

---

## Important Notes

- This skill runs **once**. After bootstrap, delete the `bootstrap-agent/` directory.
- Always confirm before running destructive or external commands (git init, gh repo create).
- If `gh` CLI is not authenticated, tell Steve to run `gh auth login` first.
- The repo name convention is `stevesimpson418/{name}-ai` (private repo).
- All generated files should pass `lefthook run pre-commit` before the initial commit.
