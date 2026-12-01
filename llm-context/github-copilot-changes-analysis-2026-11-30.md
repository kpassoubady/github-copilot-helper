# GitHub Copilot Changes vs. github-copilot-helper

- Date: 2026-11-30
- Scope: GitHub Copilot changes from the Oct-Nov 2026 changelog and current docs, compared against this repo (`main`, HEAD `fc85dd8`).
- Repo state at analysis time: one uncommitted edit exists in `.github/instructions/repo-customization.instructions.md`. It was not touched.
- Method: read the GitHub changelog (`copilot` label), GitHub Docs (customization cheat sheet, hooks reference, custom agents configuration, agent skills, plugins), VS Code docs (hooks, custom agents, agent skills, custom instructions), and the repo files. Ran `./install.sh -d` dry runs for project and global mode. Nothing was written.
- Limits: some changelog items are cited from headlines only and are marked "headline". Docs change often, so re-check before acting.

## Implementation Checklist

Status: COMPLETE (see Open items). New sessions: read this section first, resume at the first unchecked item, and tick items (`[x]`) as soon as they are done and verified. Add notes under "Decisions and findings" when you deviate.

Verification commands: `./install.sh -d /tmp/test-project`, `./install.sh -d -g`, `./install.sh /tmp/test-project` (throw-away dir), `npx markdownlint-cli2 "**/*.md"`, plus the hook smoke tests in step 2.

### Step 1: Verify against current docs

- [x] Hooks reference: `.github/hooks/*.json`, `version: 1`, camelCase events, `bash`/`powershell`/`command`, `cwd`, `timeoutSec`, stdin JSON payload (`toolName`, `toolArgs`), `permissionDecision` output
- [x] Custom agents: `.agent.md`, tool aliases (`execute`, `read`, `edit`, `search`, `agent`, `web`, `todo`), `skills`, `model`, `hooks` frontmatter
- [x] Instruction, skill, and agent discovery paths (project and personal)
- [x] Plugin format: Agent Plugins 1.0 `plugin.json`, `skills/`, `com.github.copilot/agents/`, `.github/plugin/marketplace.json`

### Step 2: Hooks (replace deprecated wiring)

- [x] Add `hooks/scripts/_common.sh` (stdin JSON parsing, deny helper)
- [x] Rewrite `format-on-save.sh`, `lint-before-commit.sh`, `test-before-push.sh` to read stdin JSON and live under `hooks/scripts/`
- [x] Add `hooks/scripts/session-context.sh` (`sessionStart` example)
- [x] Add `hooks/quality-gates.json` (`version: 1`)
- [x] Smoke-test every hook against sample payloads (allow, deny, no-jq paths)
- [x] Remove old `hooks/*.sh` locations (moved with `git mv`)

### Step 3: Installers (fix target paths, remove deprecated settings wiring)

- [x] `install.sh`: new path mapping (project and global), `.agent.md` / `.prompt.md` / `.instructions.md` renames, flatten agents, rewrite hook paths for global installs
- [x] `install.sh`: remove `github.copilot.advanced` / `jq` / `.vscode/settings.json` block (replaced by a note that flags legacy `.github/copilot/*` dirs and a leftover settings block)
- [x] `install.sh`: `COPILOT_HOME` (default `~/.copilot`) replaces `GITHUB_COPILOT_HOME` / `~/.github-copilot`
- [x] `install.sh`: `-a/--agents-md` option (base instructions as `AGENTS.md`)
- [x] `install.ps1`: same changes (`-AgentsMd`)
- [x] Dry runs for project and global, both scripts (`pwsh` is installed locally)
- [x] Real install into throw-away dirs (including a `COPILOT_HOME` with a space); bash and pwsh trees are identical apart from the rewritten global hook path; re-run skips existing files

### Step 4: Content

- [x] Add `applyTo` / `description` frontmatter to `rules/*.md` and overlay `instructions/*.md` (`token-efficiency`, `async`, `monorepo` are description-only so they load on demand rather than always)
- [x] Add `description` frontmatter to `prompts/*.md`
- [x] Update agent `tools` to current aliases; add `skills:` where a helper skill matches (`code-reviewer` -> `security-audit`, `performance-optimizer` -> `perf-audit`, `test-writer` -> `increase-coverage`). `edit` was added to `debugger`, `documenter`, `refactorer`, and `test-writer` because their descriptions say they change files; the legacy names never granted that
- [x] Add `formatter` agent with an agent-scoped hook (`agents/building-blocks/formatter.md`)
- [x] Update `skills/install-github-copilot-helper/SKILL.md` verification paths
- [x] Reference secret scanning in `skills/security-audit/SKILL.md`
- [x] Model guidance: ordered `model:` / `reasoning-effort:` note in `rules/token-efficiency.md` (no model names hardcoded)

### Step 5: Plugin packaging

- [x] `scripts/build-plugin.sh` generating `plugins/github-copilot-helper/` (skills plus `com.github.copilot/agents/`; skips the `formatter` agent because it needs the hook script, and the `install-github-copilot-helper` skill because it is about the installer)
- [x] `.github/plugin/marketplace.json`
- [x] Generated and validated the plugin directory (JSON valid, 6 skills, 7 agents). Added `plugins/` to `.markdownlintignore` (generated copies)
- [x] Verified with the real CLI (v1.0.85, isolated `COPILOT_HOME`): `copilot plugin marketplace add <repo>` and `copilot plugin install github-copilot-helper@github-copilot-helper` succeed and report 6 skills. Agent loading was not checked (needs an interactive session)
- [ ] Not verified: hooks firing inside a live Copilot session (needs auth and a model). Scripts were tested against sample payloads only. Run a real session in a throw-away repo and try `git commit` with a failing linter

### Step 6: Documentation

- [x] `README.md` (install locations, plugin install, team rollout, `gh skill`, hooks setup, built-in CLI agents overlap, upgrade notes). The `/settings` dashboard is not mentioned; it is a CLI UI detail
- [x] `CLAUDE.md` "Adding New Content" and hook-wiring note
- [x] `CONTRIBUTING.md`
- [x] `CHANGELOG.md` (Unreleased, including a "Removed" section; the previous "Unreleased" block was renamed `[1.3.0]`)
- [x] `markdownlint` passes for all repo content (5 pre-existing MD058 hits remain in `.agents/`, `.claude/`, `.devin/`, `.github/copilot/`, which are not part of this repo's content)

### Step 7: Wrap-up

- [x] Status COMPLETE. Remaining items are listed under "Open items" below

### Open items

- Hooks were not exercised inside a live Copilot session (needs auth and a model). Try `git commit` with a failing linter in a throw-away repo.
- The `formatter` agent's scoped hook uses the PascalCase `PostToolUse` name (VS Code-compatible payload). The script handles both payload shapes, but agent loading and scoped hook execution were not checked in a session.
- `com.github.copilot/rules/` is not used. The plugin rules format is not documented well enough to package `rules/` safely.
- Not implemented on purpose: Copilot Evals, browser interaction, Copilot app automations, JetBrains automation, code review billing, `/settings` dashboard mention.
- Version bump and release tag are left to the maintainer (changelog entry is under Unreleased).
- The uncommitted edit to `.github/instructions/repo-customization.instructions.md` predates this work and was left alone.

### Decisions and findings

- Hooks are shipped through the installer only. The plugin does not include hooks: the docs define `${PLUGIN_ROOT}` expansion for MCP and LSP configs, not for hook commands, and a `preToolUse` command hook that cannot find its script crashes and denies every tool call (fail-closed).
- Hook scripts must never exit non-zero by accident. Deliberate denials emit one JSON `permissionDecision` object and exit 0.
- Global install target is `COPILOT_HOME` (default `~/.copilot`), which matches the personal locations in the docs. Prompt files have no personal `~/.copilot` location, so the global install skips `prompts` and says so.
- Deliberately not implemented (low priority or unreviewed): Copilot Evals, browser interaction, Copilot app automations, code review billing.

## Summary

1. **The installer's project mode writes to paths Copilot does not discover.** Only `.github/copilot-instructions.md` (from `instructions/base.md`) lands where Copilot reads it. Skills, agents, prompts, and hooks land under `.github/copilot/`, and the module folder is dropped. Confirmed by dry run.
2. **Hook wiring is broken.** The installer writes commands that point to `.github/copilot/hooks/*.sh`, which the installer never creates. It also writes a `github.copilot.advanced.hooks` key that is not in the current hooks docs. The documented location is `.github/hooks/*.json` with `"version": 1`.
3. **Hook scripts use the wrong input contract.** `format-on-save.sh` reads a file path from `$1`. Copilot hooks receive event JSON on stdin.
4. **Several new capabilities are missing**: plugins and marketplaces, team defaults, agent-scoped hooks, the richer custom agent frontmatter, built-in CLI agents, `gh skill`, and AGENTS.md as a shared instruction format.
5. **Enterprise controls change distribution.** `strictPluginOnlyCustomization` (Nov 16) can block standalone skills, agents, and hooks in managed orgs. Copying files is no longer enough; a plugin is the durable path.

## 1. Existing repo content that does not match current Copilot

| Area | Repo today | Current Copilot behavior | Severity |
|------|-----------|--------------------------|----------|
| Project install paths | `install.sh` and `install.ps1` copy to `.github/copilot/<rest>`. Example dry run: `agents/building-blocks/code-reviewer.md` becomes `.github/copilot/building-blocks/code-reviewer.md`. `skills/create-pr/SKILL.md` becomes `.github/copilot/create-pr/SKILL.md`. | Discovered locations: `.github/skills/<name>/SKILL.md` (also `.claude/skills`, `.agents/skills`), `.github/agents/*.agent.md` (or `.md`), `.github/prompts/*.prompt.md`, `.github/instructions/**/*.instructions.md`, `.github/hooks/*.json`. | High |
| Global install | Installs to `~/.github-copilot/` (`GITHUB_COPILOT_HOME`). Dry run also drops the module folder for agents and skills. | Personal skills: `~/.copilot/skills` or `~/.agents/skills`. Personal agents: `~/.copilot/agents`. Personal instructions: `~/.copilot/copilot-instructions.md` and `~/.copilot/instructions/**`. `~/.github-copilot` is not a listed location. | High |
| Instruction templates | Non-base instructions go to `.github/copilot/instructions-<name>.md` (`install.sh` lines 191-197). | Copilot discovers `.github/instructions/*.instructions.md` with `applyTo` frontmatter. These templates have no frontmatter and are not discovered. | Medium |
| Prompts | `prompts/*.md`, with no `.prompt.md` suffix. Installed to `.github/copilot/prompts/`. | Discovered as `.github/prompts/*.prompt.md`. | Medium |
| Hook config | Writes `github.copilot.advanced.hooks` (`PreToolUse` and `PostToolUse` arrays with `command` and `matcher`) into `.vscode/settings.json`. Commands point to `.github/copilot/hooks/*.sh`. Same logic in `install.ps1` lines 253-265. | Documented: `.github/hooks/*.json` with `"version": 1` and a `hooks` map keyed by camelCase events (`preToolUse`, `postToolUse`, `sessionStart`, and so on). Entries use `bash` / `powershell` / `command`, `cwd`, `env`, and `timeoutSec`. Inline `hooks` are also accepted in `.github/copilot/settings.json`. | High |
| Hook script input | `format-on-save.sh` sets `FILE_PATH="$1"` under `set -euo pipefail`. | Hooks receive event details as JSON on stdin. With no argument, the script exits on an unbound variable and does nothing useful. | Medium |
| Hook matchers | Matcher strings like `Bash(git commit*)` and `Edit\|Write` are Claude-style. | Matcher semantics are defined per event in the hooks reference. Re-check these against the reference before relying on them. | Medium |
| Agent tool names | Agents use `codebase`, `githubRepo`, `terminalLastCommand` (for example `agents/building-blocks/code-reviewer.md`). | Copilot aliases are `execute`, `read`, `edit`, `search`, `agent`, `web`, `todo`. Unrecognized names are ignored, so an agent may get fewer tools than intended. The Local harness accepts VS Code tool names; I did not verify its exact list. | Medium |
| Agent file name | `*.md` | `.agent.md` is the VS Code convention. `.md` is still accepted. | Low |
| Instructions frontmatter | `.github/instructions/repo-customization.instructions.md` (uncommitted) changed `applyTo` from a YAML list to a comma-separated string. | Docs describe `applyTo` as one or more comma-separated globs. The uncommitted change matches the docs. | Info |
| Local copies | `.github/copilot/` is excluded via `.git/info/exclude` and holds skill copies (for example `excalidraw-diagram-creator`, `skill-validator`) that differ from `skills/`. | Not a Copilot issue, but local copies can drift from the repo source. | Info |
| Model names | No model names are hardcoded in the repo. `rules/token-efficiency.md` and `instructions/token-efficiency.md` describe tiers in general terms. | Models are retired often (see section 2). | OK, keep this policy |
| `base.md` | Installed correctly to `.github/copilot-instructions.md`. | Supported. | OK |

Unverified: the README's `github.copilot.chat.codeGeneration.instructions` setting for global install. I did not confirm that it is still supported.

## 2. Deprecated or retired items that affect this repo

| Item | Date | Impact on the helper |
|------|------|---------------------|
| Custom agent `infer` property retired. Use `disable-model-invocation` and `user-invocable` instead. | Current docs | None today. The repo does not use `infer`. Keep it that way. |
| VS Code `chat.modeFilesLocations` deprecated. `.chatmode.md` files are renamed to `.agent.md`. | VS Code docs | None. The repo has no chatmode files. |
| VS Code Local harness retires. Docs steer to the Copilot harness. | Feb 2027 (changelog Nov 16) | The hooks and agent guidance should be written for the Copilot harness. |
| Model retirements: Claude Opus 4.8, Claude Opus 5, and GPT-5.6 Terra deprecated on 2026-11-16. Suggested replacements include Claude Opus 5.5 and GPT-6.1 Sol or GPT-6 Luna. Claude Opus 4.8 (fast) deprecated 2026-11-30. MAI-Code-1.1-Flash deprecation scheduled for December. | Nov 16 and Nov 30 changelog | None, because no model names are hardcoded. Keep it that way. |
| Copilot code review billing defaults to the organization starting 2026-12-30 for members with no saved choice. | Nov 25 changelog | Awareness only. The helper does not document code review billing. |
| `strictPluginOnlyCustomization` managed setting. Admins can require skills, agents, hooks, MCP servers, or extensions to come from plugins or managed settings. | Nov 16 changelog | Standalone copies from this helper can be blocked in managed orgs. Plugin packaging is the durable distribution path. |

## 3. New Copilot features missing from the helper

| Feature | Source | Helper coverage | Suggested addition |
|---------|--------|-----------------|--------------------|
| Plugins and marketplaces. Agent Plugins 1.0 uses `plugin.json`, root-level `skills/` and `mcp.json`, and `com.github.copilot/` for agents, hooks, and rules. A `marketplace.json` lists plugins. | GitHub Docs: plugins | None | Package the helper as a plugin, with a marketplace entry. This makes the installer optional. |
| Team customizations (GA). Team maintainers select plugins as team defaults. | Nov 18 changelog | None | Document a team rollout path in the README. |
| Hooks: many events (`sessionStart`, `sessionEnd`, `userPromptSubmitted`, `preToolUse`, `postToolUse`, `agentStop`, `subagentStop`, `errorOccurred`, `permissionRequest`, and more). Config is JSON with `version: 1`. | GitHub Docs: hooks reference | 3 scripts, wrong format and paths | Rewrite as `.github/hooks/*.json`. Read stdin JSON. Add a `sessionStart` or `errorOccurred` example. Keep hooks under the 5-second guideline. |
| Agent-scoped hooks. Declared in custom agent frontmatter. Copilot CLI and VS Code. | Hooks reference, VS Code docs | None | Example: a `formatter` agent with a `PostToolUse` command hook. |
| Custom agent frontmatter: `model` (list), `model-policy`, `reasoning-effort`, `skills`, `agents` (subagent allowlist), `user-invocable`, `disable-model-invocation`, `hooks`, `target`. | Custom agents docs | Agents use only `name`, `description`, `tools` | Extend the agent template. Use `skills:` to connect agents to the helper's skills. |
| Built-in CLI agents: `explore`, `task`, `general-purpose`, `code-review`, `research`, `rubber-duck`, `security-review`. | Copilot CLI docs | `code-reviewer`, `debugger`, and others overlap | Document which helper agents still add value over the built-ins. |
| Agent skills across tools. Project: `.github/skills`, `.claude/skills`, `.agents/skills`. Personal: `~/.copilot/skills`, `~/.agents/skills`. `gh skill` discovers and installs skills. | Cheat sheet, skills docs | Skills are copied to the wrong path | Fix install targets. Add `gh skill` install notes. |
| AGENTS.md is a shared instruction format for Copilot, Codex, and Local. | VS Code instructions reference | Only a pointer file in this repo | Offer `instructions/base.md` as an AGENTS.md template option. |
| Targeted instructions with `applyTo`, for example `.github/instructions/*.instructions.md`. | VS Code instructions reference | No `applyTo` frontmatter | Add frontmatter to templates. Example: `web-frontend` for `**/*.tsx,**/*.css`, `testing` for test files. |
| Prompt files as `.github/prompts/*.prompt.md`, with `description` and input variables. | Cheat sheet | Plain `.md` files | Rename to `.prompt.md` and add frontmatter. |
| `.github/copilot/settings.json`: a documented repo settings file for `hooks` and `enabledPlugins`. | Hooks reference, plugins docs | The `.github/copilot/` folder is the installer's target, but no settings file is shipped | Ship an optional `settings.json` template. |
| Copilot CLI `/settings` dashboard for plugins and MCP servers. | Nov 2 changelog | None | Mention in install docs. |
| Copilot code review: adaptive effort, secret detection. | Nov 17 changelog (headline) | No review-instructions template | Mirror `prompts/review.md` as review instructions. |
| Secret scanning on demand for developers and agents. | Nov 17 changelog (headline) | `security-audit` skill does not reference it | Reference it in `skills/security-audit`. |
| GitHub Copilot Evals (public preview). | Nov 17 changelog (headline) | None | Candidate for evaluating prompts and agents. Not reviewed in detail. |
| Copilot app: Agent Merge, scheduled automations, mobile continuation. JetBrains automation (preview). | Nov 2, Nov 16, Nov 30 changelog (headline) | None | Low priority. |
| Browser interaction for Copilot. | Nov 17 changelog (headline) | None | Optional. Not reviewed in detail. |

## 4. Recommended next steps (not applied)

1. **Fix installer target paths** for project and global mode. Map modules to `.github/skills/<name>/`, `.github/agents/`, `.github/prompts/*.prompt.md`, `.github/instructions/`, and `.github/hooks/`. Re-run `./install.sh -d` to confirm.
2. **Replace hook wiring.** Ship `.github/hooks/*.json` (`version: 1`). Remove the `jq` and PowerShell `github.copilot.advanced` blocks from both installers. Update the three hook scripts to read stdin JSON.
3. **Update agent tool lists** to current aliases (`read`, `edit`, `search`, `execute`, `agent`, `web`, `todo`). Keep the legacy names only where the Local harness is still needed.
4. **Add plugin packaging** (`plugin.json` and `marketplace.json`) as the primary distribution path. Keep the installer for teams that cannot use plugins.
5. **Update docs.** Refresh README tables, the "Adding New Content" section in `CLAUDE.md`, and `CHANGELOG.md` under Unreleased.
6. **Keep the model-agnostic policy.** Consider adding guidance on thinking effort and ordered `model` lists, citing the VS Code docs.

Before implementing, check each change against the docs and run a real hook against a sample event payload.

## Sources

- GitHub Changelog, Copilot label: https://github.blog/changelog/label/copilot/
- Customize GitHub Copilot for your team (Nov 18): https://github.blog/changelog/2026-11-18-customize-github-copilot-for-your-team
- Control where GitHub Copilot customizations come from (Nov 16): https://github.blog/changelog/2026-11-16-control-where-github-copilot-customizations-come-from
- GitHub Copilot models deprecated on November 16, 2026: https://github.blog/changelog/2026-11-16-github-copilot-models-deprecated-on-november-16-2026
- Copilot code review billing will default to the organization (Nov 25): https://github.blog/changelog/2026-11-25-copilot-code-review-billing-will-default-to-the-organization/
- Automation and more in GitHub Copilot for JetBrains (Nov 30): https://github.blog/changelog/2026-11-30-automation-and-more-in-github-copilot-for-jetbrains/
- Copilot customization cheat sheet: https://docs.github.com/en/copilot/reference/customization-cheat-sheet
- Hooks for GitHub Copilot: https://docs.github.com/en/copilot/concepts/customizations/hooks
- GitHub Copilot hooks reference: https://docs.github.com/en/copilot/reference/hooks-reference
- Custom agents configuration: https://docs.github.com/en/copilot/reference/custom-agents-configuration
- Agent skills: https://docs.github.com/en/copilot/concepts/agents/about-agent-skills
- Plugins for GitHub Copilot: https://docs.github.com/en/copilot/concepts/customizations/plugins
- VS Code, configure agent hooks: https://code.visualstudio.com/docs/agent-customization/hooks.md
- VS Code, custom agents: https://code.visualstudio.com/docs/agent-customization/custom-agents.md
- VS Code, custom agent file reference: https://code.visualstudio.com/docs/agents/reference/custom-agent-file-reference.md
- VS Code, agent skills: https://code.visualstudio.com/docs/agent-customization/agent-skills.md
- VS Code, custom instructions reference: https://code.visualstudio.com/docs/agents/reference/custom-instructions-reference.md

Repo evidence: `install.sh` (lines 178-240), `install.ps1` (lines 185-265), `hooks/format-on-save.sh`, `agents/building-blocks/code-reviewer.md`, `README.md` (Hooks section), and the dry-run output of `./install.sh -d -m agents,skills,hooks /tmp` and `./install.sh -d -g -m agents,skills,hooks`.
