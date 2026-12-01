# GitHub Copilot Helper

A portable collection of GitHub Copilot customizations — instructions, prompts, rules, agents, skills, and hooks — that work across any project and platform (Unix/Windows). Install them with the scripts below or as a Copilot plugin.

## Why This Repo Is Useful

GitHub Copilot is only as good as the context you give it. Out of the box, it doesn't know your team's coding standards, naming conventions, or preferred patterns — so suggestions tend to be generic and inconsistent across projects.

This repo gives you a ready-made, reusable set of Copilot customizations — instructions, prompts, rules, and agents — that you can install globally (once for every project) or per-project in seconds. The result:

- **Consistent suggestions** that follow your standards instead of generic boilerplate
- **Faster onboarding** for new repos and new teammates — no re-writing the same guidelines each time
- **Better code reviews, tests, refactors, and docs** via specialized agents and prompt templates
- **Cross-platform** — same setup works on macOS, Linux, and Windows
- **No lock-in** — plain Markdown files you can fork, edit, or extend for your own team

## What's Included

| Folder | Purpose | Description |
|--------|---------|-------------|
| `instructions/` | Copilot instructions | Repository-level `.github/copilot-instructions.md` templates |
| `prompts/` | Reusable prompts | Common prompts for code review, refactoring, testing |
| `rules/` | Coding standards | Language-specific style guides and best practices |
| `agents/` | Custom subagents | Specialized personas (`building-blocks/` and `orchestrators/`) |
| `skills/` | Agent skills | Multi-step workflows for autonomous execution |
| `hooks/` | Agent hooks | `quality-gates.json` plus shell scripts (formatting, linting, testing) |
| `templates/` | Starter templates | Quick-start templates for new projects |

## Quick Start

### Global Install (User-Level)

Install once, applies to all projects:

```bash
# Unix/macOS
./install.sh -g

# Windows PowerShell
.\install.ps1 -Global
```

This installs to `~/.copilot/` (customizable via the `COPILOT_HOME` env var). Prompt files have no user-level location, so the global install skips them.

### Project Install

Install to a specific project:

```bash
# Unix/macOS
./install.sh /path/to/your/project

# Windows PowerShell
.\install.ps1 -TargetPath "C:\path\to\your\project"
```

This copies files to the locations Copilot discovers under the project's `.github/` directory (see [Install Locations](#install-locations)).

## Install Options

### Unix/macOS

```bash
# Global install (user-level)
./install.sh -g

# Project install
./install.sh /path/to/project

# Preview without copying (dry run)
./install.sh -d -g
./install.sh -d /path/to/project

# Force overwrite existing files
./install.sh -f -g
./install.sh -f /path/to/project

# Also write the base instructions as AGENTS.md (project mode)
./install.sh -a /path/to/project

# Install specific modules only
./install.sh -g -m instructions
./install.sh -m "instructions,rules,agents,skills,hooks" /path/to/project
```

### Windows (PowerShell)

```powershell
# Global install (user-level)
.\install.ps1 -Global

# Project install
.\install.ps1 -TargetPath "C:\path\to\project"

# Preview without copying (dry run)
.\install.ps1 -Global -DryRun
.\install.ps1 -DryRun -TargetPath "C:\path\to\project"

# Force overwrite existing files
.\install.ps1 -Global -Force
.\install.ps1 -Force -TargetPath "C:\path\to\project"

# Also write the base instructions as AGENTS.md (project mode)
.\install.ps1 -AgentsMd -TargetPath "C:\path\to\project"

# Install specific modules only
.\install.ps1 -Global -Modules "instructions,agents"
.\install.ps1 -Modules "instructions" -TargetPath "C:\path\to\project"
```

## Install as a Plugin

Skills and custom agents are also packaged as a Copilot plugin (Agent Plugins 1.0), so you can skip the installer:

```bash
# Copilot CLI
copilot plugin marketplace add kpassoubady/github-copilot-helper
copilot plugin install github-copilot-helper@github-copilot-helper
```

In VS Code or the Copilot app, add the same repository as a marketplace from **Customize** and install `github-copilot-helper`.

- The plugin contains the skills and the agents (without `formatter`, which needs the hook scripts). Instructions, rules, prompts, and hooks are not packaged — use the installer for those.
- Plugins are the durable path in managed organizations: when an admin sets `strictPluginOnlyCustomization`, standalone skills, agents, and hooks copied into a repo can be blocked, while plugin content stays eligible.
- The plugin directory `plugins/github-copilot-helper/` is generated. After editing `skills/` or `agents/`, run `./scripts/build-plugin.sh` and commit the result.

### Team rollout

Team maintainers can select this plugin as a team default (Team customizations), and a repository can enable it for everyone with `enabledPlugins` in `.github/copilot/settings.json`. Individual skills can also be installed from this repository with `gh skill install` (GitHub CLI, preview).

## How GitHub Copilot Uses These

### Install Locations

| Module | Project (`.github/`) | Global (`~/.copilot/`) |
|--------|----------------------|------------------------|
| `instructions/base.md` | `copilot-instructions.md` (and `AGENTS.md` with `-a`) | `copilot-instructions.md` |
| other `instructions/*.md` | `instructions/<name>.instructions.md` | `instructions/<name>.instructions.md` |
| `rules/*.md` | `instructions/rules/<name>.instructions.md` | `instructions/rules/<name>.instructions.md` |
| `prompts/*.md` | `prompts/<name>.prompt.md` | not supported (skipped) |
| `agents/**/<name>.md` | `agents/<name>.agent.md` | `agents/<name>.agent.md` |
| `skills/<name>/` | `skills/<name>/` | `skills/<name>/` |
| `hooks/` | `hooks/quality-gates.json`, `hooks/scripts/*.sh` | same, under `~/.copilot/hooks/` |
| `templates/*.md` | `copilot-helper/templates/` (not read by Copilot; copy and customize) | same |

Instruction files with `applyTo` globs load only for matching files. Files with only a `description` load on demand. Global installs rewrite hook script paths to absolute paths. Use `COPILOT_HOME` to move the global location.

### Upgrading from older installs

Older versions wrote to `.github/copilot/` (project) and `~/.github-copilot/` (global), which Copilot never read, and wired hooks through a `github.copilot.advanced` block in `.vscode/settings.json`. Re-run the installer, then delete those leftovers manually — the installer prints a note when it finds them.

## Hooks Setup

Hooks load from `.github/hooks/*.json` (Copilot CLI and the cloud agent). The installer copies `quality-gates.json` and the scripts; there is nothing to wire into VS Code settings. Hook entries use `bash` commands, so on Windows run Copilot where `bash` is available (Git Bash or WSL).

Hook scripts read the event JSON from stdin (`toolName`, `toolArgs`) and need `jq` to parse it. Without `jq`, the commit and push gates still match on the raw payload and the formatter does nothing. A blocking hook prints one `permissionDecision` JSON object and exits 0. Test a hook locally:

```bash
echo '{"toolName":"bash","toolArgs":{"command":"git commit -m x"}}' | bash .github/hooks/scripts/lint-before-commit.sh
```

## Current Contents

### Instructions

| File | What it does |
|------|-------------|
| `instructions/base.md` | Core instructions for all projects |
| `instructions/web-frontend.md` | Frontend-specific (React, TypeScript, CSS) |
| `instructions/backend-api.md` | Backend API patterns (REST, validation) |
| `instructions/testing.md` | Test-writing guidelines |
| `instructions/async.md` | Async/concurrency patterns |
| `instructions/monorepo.md` | Monorepo workspace guidelines |
| `instructions/cicd.md` | Basic CI/CD with GitHub Actions |
| `instructions/token-efficiency.md` | Expanded model/context/response efficiency guide (companion to `rules/token-efficiency.md`) |

### Prompts

| File | What it does |
|------|-------------|
| `prompts/review.md` | Code review checklist prompt |
| `prompts/refactor.md` | Safe refactoring prompt |
| `prompts/document.md` | Documentation generation prompt |
| `prompts/test.md` | Test generation prompt |
| `prompts/performance.md` | Performance optimization prompt |

### Rules

| File | What it does |
|------|-------------|
| `rules/general.md` | Universal coding standards |
| `rules/typescript.md` | TypeScript-specific guidelines |
| `rules/java.md` | Java-specific guidelines |
| `rules/python.md` | Python-specific guidelines |
| `rules/token-efficiency.md` | Model selection and context/response efficiency for Copilot Chat |

### Agents (Subagents)

Agents are split into two categories: Orchestrators (decision makers) and Building Blocks (doers).

| File | What it does |
|------|-------------|
| `agents/orchestrators/architect.md` | System design and technology selection |
| `agents/building-blocks/code-reviewer.md` | Review code for correctness, security, performance |
| `agents/building-blocks/test-writer.md` | Generate comprehensive tests with edge cases |
| `agents/building-blocks/refactorer.md` | Safely refactor code while preserving behavior |
| `agents/building-blocks/documenter.md` | Generate JSDoc/Javadoc/docstrings and API docs |
| `agents/building-blocks/debugger.md` | Diagnose and fix bugs systematically |
| `agents/building-blocks/performance-optimizer.md` | Analyze performance bottlenecks and suggest optimizations |
| `agents/building-blocks/formatter.md` | Make edits and auto-format them through an agent-scoped hook |

Agents use the current tool aliases (`read`, `search`, `edit`, `execute`, `web`) and some declare `skills:` to load matching helper skills. Copilot CLI also ships built-in agents (`explore`, `task`, `general-purpose`, `code-review`, `research`, `rubber-duck`, `security-review`); the helper agents add project-specific checklists on top of them, so pick whichever fits.

### Skills

Agent Skills provide Copilot with multi-step workflows.

| File | What it does |
|------|-------------|
| `skills/create-pr/SKILL.md` | Commits changes, pushes a branch, and opens a pull request |
| `skills/dev-workflow/SKILL.md` | TDD workflow state machine for feature development |
| `skills/increase-coverage/SKILL.md` | Analyzes coverage and generates targeted test files |
| `skills/perf-audit/SKILL.md` | Performs a parallel repository-wide performance audit |
| `skills/security-audit/SKILL.md` | Systematically checks for OWASP vulnerabilities |

### Hooks

Hooks run deterministic scripts at specific points in Copilot's loop. They are wired by `hooks/quality-gates.json`.

| File | Copilot hook event | What it does |
|------|--------------------|--------------|
| `hooks/scripts/format-on-save.sh` | `postToolUse` (`edit\|create`) | Auto-formats edited files using prettier/black/gofmt/rustfmt/google-java-format |
| `hooks/scripts/lint-before-commit.sh` | `preToolUse` (`bash\|powershell`, `git commit`) | Denies the commit when linting staged files fails |
| `hooks/scripts/test-before-push.sh` | `preToolUse` (`bash\|powershell`, `git push`) | Denies the push when tests fail |
| `hooks/scripts/session-context.sh` | `sessionStart` | Injects the current branch and uncommitted file count as context |
| `hooks/scripts/_common.sh` | — | Shared stdin-JSON parsing and `deny` helper (sourced by the others) |

A timed-out hook fails open, and a crashing `preToolUse` command hook denies the tool call, so keep scripts defensive. The test hook has a 300 second timeout; the others are short.

## Customizing Instructions

To customize for your project:

1. Run the installer to copy the base template
2. Edit `.github/copilot-instructions.md` in your project
3. Add project-specific context, naming conventions, or constraints

## Adding New Customizations

Drop files into the appropriate folder:

- **Instructions** — `.md` files in `instructions/` (add `description` and optionally `applyTo` frontmatter)
- **Prompts** — `.md` files in `prompts/` (add `description` frontmatter)
- **Rules** — `.md` files in `rules/` (add `applyTo` frontmatter for the files they cover)
- **Agents** — `.md` files in `agents/building-blocks/` or `agents/orchestrators/`
- **Skills** — Directories in `skills/` containing a `SKILL.md`
- **Hooks** — Scripts in `hooks/scripts/`, registered in `hooks/quality-gates.json`
- **Templates** — `.md` files in `templates/`

After changing `skills/` or `agents/`, run `./scripts/build-plugin.sh` to refresh the plugin.

## File Format

Instructions use Markdown. Keep them concise — Copilot has context limits. Path-specific files start with optional frontmatter:

```markdown
---
description: "Use when editing API handlers."
applyTo: "**/api/**,**/routes/**"
---
# Project Guidelines

## Code Style
- Use camelCase for variables
- Prefer const over let

## Architecture
- Follow clean architecture patterns
- Keep functions under 20 lines
```

## Uninstall

The installer only copies files — it never deletes. To remove, manually delete the installed files from your project's `.github/` directory (`copilot-instructions.md`, `instructions/`, `prompts/`, `agents/`, `skills/`, `hooks/`) or from `~/.copilot/`. To remove the plugin: `copilot plugin uninstall github-copilot-helper`.

## Contributing

1. Fork the repository
2. Add your customizations to the appropriate folder
3. Test with the installer
4. Submit a pull request

## License

MIT
