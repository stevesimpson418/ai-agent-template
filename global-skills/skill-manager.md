---
name: skill-manager
version: 1.0.0
description: |
  Global skill version management — check installed versions, compare against releases, and update skills.
  Works across any AI agent repo by detecting the GitHub remote from the current working directory.
  Trigger when: "show version of X", "what version is X", "check skill versions", "update my skills", "update skills to vX.Y.Z", "install X from local", "skill versions", "skill manager".
  Do NOT trigger for: general questions about what skills are available or how to use a skill.
---

# Skill Manager

Global skill that manages skill versions across any AI agent repo. Detects the current repo from `git remote get-url origin` and queries GitHub releases for version comparison.

---

## Detecting the Current Repo

Before any GitHub API call, determine the current repo:

1. Run `git remote get-url origin` in the current working directory
1. Extract `owner/repo` from the URL:
   - SSH format: `git@github.com:owner/repo.git` → `owner/repo`
   - HTTPS format: `https://github.com/owner/repo.git` → `owner/repo`
1. Strip the `.git` suffix if present
1. Use this as `{OWNER}/{REPO}` in all GitHub API URLs below

If `git remote get-url origin` fails (not a git repo or no remote), tell Steve and ask which repo to target.

---

## Workflow

### Show version of a skill

When Steve asks: "show version of X", "what version is X"

1. Look at the loaded skill's frontmatter in your context — the `version:` field is right there
1. Report: "X is at version 1.2.0"
1. If the skill isn't loaded in your context, read `skills-manifest.json` from the repo root

### Check all skill versions

When Steve asks: "check skill versions", "what versions do I have"

1. Read `skills-manifest.json` from the current repo root, or read the `version:` field from every loaded skill's frontmatter
1. Present a table of all skills and their installed versions

### Update my skills (compare against latest release)

When Steve asks: "update my skills", "are my skills up to date"

1. Detect the repo (see above)
1. Use WebFetch to get the latest release:
   `https://api.github.com/repos/{OWNER}/{REPO}/releases/latest`
1. From the response, find the `skills-manifest.json` asset in the `assets` array
1. Use WebFetch to download the manifest from the asset's `browser_download_url`
1. Compare each skill's version in the manifest against the version in the loaded skill frontmatter or local `skills-manifest.json`
1. Report a table showing installed vs latest version and status (Up to date / Update available)
1. If updates are available, ask Steve if he wants to install them

### Update all skills to a specific release

When Steve asks: "update all skills to release v0.3.0", "install skills from v0.2.0"

1. Detect the repo (see above)
1. Use WebFetch to get the specific release:
   `https://api.github.com/repos/{OWNER}/{REPO}/releases/tags/v0.3.0`
1. Download the `skills-manifest.json` asset to see which skills and versions are in that release
1. For each skill that needs updating, fetch the SKILL.md content from that tag:
   `https://api.github.com/repos/{OWNER}/{REPO}/contents/.claude/skills/{skill-name}/SKILL.md?ref=v0.3.0`
1. The response `content` field is base64-encoded — decode it
1. Present each skill's full content to Steve, one at a time, for pasting into Cowork's skill customisation page
1. Format: show the skill name, version change, then the full SKILL.md content in a code block

### Install a specific skill from a release

When Steve asks: "install X from v0.2.0"

Same as above but for a single skill only.

### Install from local

When Steve asks: "install X from local", "use local version of X"

1. Read the SKILL.md file from the current repo:
   Path: `.claude/skills/{skill-name}/SKILL.md`
1. Present the full content for Steve to paste into Cowork's skill customisation page
1. Note: "This is the local development version — it may differ from the latest release"

---

## Important Notes

- This is a **global skill** — it works across any agent repo by detecting the git remote
- Cowork cannot auto-update skills — Steve must manually paste the content into the skill customisation page
- Always show the version change clearly (e.g., "1.0.0 → 1.2.0") when updating
- The GitHub API returns JSON — parse it, don't dump raw JSON to Steve
- If a WebFetch fails (rate limit, network), tell Steve and suggest trying again or checking manually
- Release versions use the `v` prefix (e.g., `v0.2.0`), skill versions do not (e.g., `1.0.0`)
- If the repo has no releases yet, tell Steve — there's nothing to compare against
