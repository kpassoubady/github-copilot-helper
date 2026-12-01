# Contributing to GitHub Copilot Helper

## Adding New Content

### Instructions
Add `.md` files to `instructions/`. These are templates for repository-level Copilot instructions.

- `base.md` is installed as the main `.github/copilot-instructions.md`
- Other files are installed as `.github/instructions/<name>.instructions.md`; add `description` and, when file-specific, `applyTo` frontmatter

### Prompts
Add `.md` files to `prompts/` with a `description` frontmatter field. They are installed as `.github/prompts/<name>.prompt.md`.

### Rules
Add `.md` files to `rules/` with an `applyTo` frontmatter glob. These are language or framework-specific guidelines.

### Agents
Add `.md` files to `agents/` with YAML frontmatter:

```yaml
---
name: agent-name
description: What this agent does
tools:
  - read
  - search
---
```

Use the current tool aliases (`read`, `search`, `edit`, `execute`, `agent`, `web`, `todo`). See the [custom agents reference](https://docs.github.com/en/copilot/reference/custom-agents-configuration) for all fields.

### Skills and Hooks
Skills live in `skills/<name>/SKILL.md`. Hooks are scripts in `hooks/scripts/` registered in `hooks/quality-gates.json`. After changing skills or agents, run `./scripts/build-plugin.sh` and commit the regenerated `plugins/` directory.

### Templates
Add `.md` files to `templates/`. These are starter templates for users to customize.

## Testing

### Unix/macOS
```bash
# Dry run to see what would be installed
./install.sh -d /path/to/test/project

# Actual install
./install.sh /path/to/test/project
```

### Windows
```powershell
# Dry run
.\install.ps1 -DryRun -TargetPath "C:\path\to\test\project"

# Actual install
.\install.ps1 -TargetPath "C:\path\to\test\project"
```

## Guidelines

- Keep instructions concise — Copilot has context limits
- Use clear, actionable language
- Follow existing formatting patterns
- Test both Unix and Windows install scripts
- No organization-specific references

## Pull Request Process

1. Fork the repository
2. Create a feature branch
3. Add your changes
4. Test the install scripts
5. Submit a pull request with a clear description
