# GitHub Copilot Helper — Project Guide

A portable collection of GitHub Copilot customizations (instructions, prompts, rules, agents, skills, hooks, templates) installable globally or per-project via `install.sh` / `install.ps1`, or as a Copilot plugin (skills and agents).

## Repository Layout

| Path | Purpose |
|------|---------|
| `instructions/` | `.github/copilot-instructions.md` templates (base + overlays) |
| `prompts/` | Reusable slash-command prompts (review, refactor, test, …) |
| `rules/` | Language-specific coding standards (TypeScript, Java, Python, …) |
| `agents/building-blocks/` | Single-purpose agent personas (reviewer, debugger, …) |
| `agents/orchestrators/` | High-level decision-making agents (architect, …) |
| `skills/` | Multi-step SKILL.md workflow files for autonomous execution |
| `hooks/` | `quality-gates.json` (hook config, `version: 1`) and `scripts/*.sh` |
| `templates/` | Starter templates users copy and customize |
| `install.sh` | Unix/macOS installer |
| `install.ps1` | Windows PowerShell installer |
| `scripts/build-plugin.sh` | Generates `plugins/github-copilot-helper/` (committed output) |
| `plugins/` | Generated Agent Plugins 1.0 plugin; do not edit by hand |
| `.github/plugin/marketplace.json` | Marketplace catalog pointing at the plugin |
| `llm-context/` | Analysis notes and migration checklists for future sessions |

## Verification / Testing

There are no automated tests. Verify changes with a dry run before committing:

```bash
# Preview what would be installed (no files written)
./install.sh -d -g
./install.sh -d /tmp/test-project

# Actual install to a throw-away dir (use COPILOT_HOME=/tmp/x for -g)
./install.sh /tmp/test-project

# Windows
.\install.ps1 -DryRun -Global
.\install.ps1 -DryRun -TargetPath "C:\Temp\test-project"
```

After editing `skills/` or `agents/`, regenerate the plugin:

```bash
./scripts/build-plugin.sh
```

After editing a hook script, pipe a sample event into it (see README "Hooks Setup").

After editing any Markdown file, run the linter:

```bash
npx markdownlint-cli2 "**/*.md"
```

(Ignored paths are listed in `.markdownlintignore`.)

## Adding New Content

### Instructions (`instructions/`)
- `base.md` is installed as `.github/copilot-instructions.md` (no frontmatter) — keep it short and universal.
- Overlay files (e.g. `web-frontend.md`) are installed as `.github/instructions/<name>.instructions.md`. Give each a `description` and, when it targets specific files, an `applyTo` glob string (comma-separated).

### Prompts (`prompts/`)
Markdown files with a `description` frontmatter field, installed as `.github/prompts/<name>.prompt.md`. Each file should focus on a single task and include example usage in a code block.

### Rules (`rules/`)
Language or framework-specific guidelines. One file per language, with an `applyTo` glob for the files it covers. Installed as `.github/instructions/rules/<name>.instructions.md`.

### Agents (`agents/`)
Require YAML front matter:

```yaml
---
name: agent-name
description: One-line summary
tools:
  - read
  - search
---
```

Use the current tool aliases (`read`, `search`, `edit`, `execute`, `agent`, `web`, `todo`); unrecognized names are ignored. Optional fields: `skills` (helper skills to load), `model` / `reasoning-effort` (never hardcode model names in shared templates), `hooks` (agent-scoped). Do not use the retired `infer` property; use `disable-model-invocation` / `user-invocable`. Files are installed flattened as `.github/agents/<name>.agent.md`. See the [custom agents reference](https://docs.github.com/en/copilot/reference/custom-agents-configuration) and the [VS Code agent file reference](https://code.visualstudio.com/docs/agents/reference/custom-agent-file-reference.md).

- Place single-purpose personas under `agents/building-blocks/`.
- Place orchestrating agents under `agents/orchestrators/`.

### Skills (`skills/<name>/SKILL.md`)
Multi-step workflow files. Follow the format used by existing skills (`dev-workflow`, `increase-coverage`, `perf-audit`, `security-audit`).

### Hooks (`hooks/`)
Bash scripts in `hooks/scripts/`, registered in `hooks/quality-gates.json` (`"version": 1`, camelCase events such as `preToolUse`). Each script comment must document:
- The Copilot hook event (`preToolUse`, `postToolUse`, `sessionStart`, …) and its `matcher`
- The tool or command it intercepts (e.g. `git commit`, `edit`)

Scripts source `_common.sh`, read the event JSON from stdin, and must never exit non-zero by accident (a failing `preToolUse` command hook denies the tool call). Block deliberately with `deny`. To run a new hook automatically, add an entry to `quality-gates.json`; the installers copy everything under `hooks/` and need no per-hook changes. Hook scripts are not part of the plugin.

## Content Guidelines

- Keep instructions concise — Copilot has context limits.
- Use clear, actionable language (imperative mood).
- No organization-specific references — everything must work for any team.
- Follow existing Markdown formatting and heading conventions.
- Test both Unix and Windows install paths when touching `install.sh` / `install.ps1`.
- Hook commands in `hooks/quality-gates.json` and agent frontmatter reference `.github/hooks/...`; the global install rewrites that prefix to an absolute path.

## Commit Standards

Follow the project's existing commit style (Conventional Commits):

```
<type>: <short summary>
```

Common types: `feat`, `fix`, `docs`, `refactor`, `chore`.

Keep the subject line under 72 characters.
