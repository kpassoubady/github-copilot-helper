# Changelog

## [Unreleased] - Copilot Platform Alignment

### Added
- Plugin packaging: `plugins/github-copilot-helper/` (Agent Plugins 1.0), `.github/plugin/marketplace.json`, and `scripts/build-plugin.sh`
- `hooks/quality-gates.json` — hook configuration in the documented `.github/hooks/*.json` format (`version: 1`)
- `hooks/scripts/session-context.sh` — `sessionStart` hook that injects branch and working tree state
- `hooks/scripts/_common.sh` — shared stdin-JSON parsing and `deny` helper
- `agents/building-blocks/formatter.md` — example agent with an agent-scoped `PostToolUse` hook
- `-a` / `-AgentsMd` installer option to also write the base instructions as `AGENTS.md`
- `applyTo` / `description` frontmatter on rules and instruction overlays; `description` frontmatter on prompts
- `skills:` frontmatter on agents that match a helper skill
- Secret scanning guidance in `skills/security-audit`
- `llm-context/github-copilot-changes-analysis-2026-11-30.md` with the analysis and implementation checklist

### Changed
- Installers now copy to locations Copilot discovers: `.github/instructions/*.instructions.md`, `.github/prompts/*.prompt.md`, `.github/agents/*.agent.md` (flattened), `.github/skills/<name>/`, `.github/hooks/`
- Global install target is `~/.copilot` (override with `COPILOT_HOME`); prompt files are skipped in global mode because Copilot has no user-level location for them
- Rules install under `.github/instructions/rules/`; templates under `copilot-helper/templates/`
- Hook scripts moved to `hooks/scripts/` and rewritten to read the event JSON from stdin; blocking hooks emit a `permissionDecision` instead of a bare non-zero exit
- Agent `tools` use current aliases (`read`, `search`, `edit`, `execute`, `web`)
- README, CLAUDE.md, and CONTRIBUTING.md updated for the new layout

### Removed
- `GITHUB_COPILOT_HOME` and the `~/.github-copilot` global location
- The `.github/copilot/` install target for agents, skills, prompts, hooks, rules, and templates
- The `github.copilot.advanced.hooks` wiring written into `.vscode/settings.json` (`jq` block in `install.sh`, equivalent block in `install.ps1`)
- Legacy agent tool names (`codebase`, `githubRepo`, `terminalLastCommand`, `usedContext`)
- The README's `github.copilot.chat.codeGeneration.instructions` settings guidance and the manual instruction-combining section
- Old top-level `hooks/*.sh` paths and the `$1` file-path argument contract

## [1.3.0] - Token & Model Efficiency

### Added
- `rules/token-efficiency.md` - Model selection and context/response efficiency guidance for Copilot Chat
- `instructions/token-efficiency.md` - Expanded rationale and worked examples for the above

### Updated
- `instructions/base.md` - Added a short auto-applied "Efficiency" section so the core guidance loads without manual attachment
- README.md - Updated contents tables with new files

## [1.2.0] - Global Installation Support

### Added
- Global installation mode (`-g` / `-Global`) for user-level setup
- Installs to `~/.github-copilot/` (customizable via `GITHUB_COPILOT_HOME`)
- Works on both Unix/macOS and Windows

## [1.1.0] - Performance and Async Enhancements

### Added
- `instructions/async.md` - Async/concurrency patterns and best practices
- `instructions/monorepo.md` - Guidelines for monorepo workspace management
- `instructions/cicd.md` - Basic CI/CD patterns with GitHub Actions
- `agents/performance-optimizer.md` - Performance analysis and optimization agent
- `prompts/performance.md` - Performance optimization prompt
- Enhanced `templates/instructions-starter.md` with 3 worked examples

### Updated
- README.md - Updated contents tables with new files
- CONTRIBUTING.md - Minor clarifications
