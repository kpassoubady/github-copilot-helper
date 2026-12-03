# GitHub Copilot Helper FAQ

This FAQ is for students. It explains what this repository is, how it works, and how to use it to learn the customization features of GitHub Copilot.

## Contents

- [The basics](#the-basics)
- [Understanding the Copilot features](#understanding-the-copilot-features)
- [Installing and trying it](#installing-and-trying-it)
- [Using it to learn](#using-it-to-learn)
- [Troubleshooting](#troubleshooting)
- [Contributing and going further](#contributing-and-going-further)

## The basics

### What is this repository?

It is a ready-made, portable set of GitHub Copilot customizations. It contains:

- Instructions that tell Copilot your coding standards
- Prompts you can run as reusable slash commands
- Language-specific rules
- Custom agents (specialized personas such as a code reviewer or debugger)
- Skills (multi-step workflows)
- Hooks (scripts that run automatically at points in Copilot's loop)
- Templates you can copy and edit

Everything is plain Markdown, JSON, or shell script. Two installers (`install.sh` for macOS and Linux, `install.ps1` for Windows) copy these files to the places where Copilot looks for them. Skills and agents can also be installed as a Copilot plugin.

### Who is it for?

Students and developers who want to see what a well-configured Copilot setup looks like. It is a working example you can read, install, and change. It is not an application, so there is nothing to build or run.

### How does it help me understand Copilot features?

Copilot has several customization mechanisms, and the official documentation describes each one separately. This repo shows all of them side by side, with a working example of each:

| Copilot feature | Example in this repo | What you learn |
|-----------------|----------------------|----------------|
| Repository instructions | `instructions/base.md` | How always-on guidance shapes every Copilot answer |
| Path-specific instructions | `instructions/web-frontend.md`, `rules/*.md` | How `applyTo` globs load guidance only for matching files |
| Prompt files | `prompts/review.md`, `prompts/test.md` | How to package a task you repeat as a slash command |
| Custom agents | `agents/building-blocks/`, `agents/orchestrators/` | How to give Copilot a role, a tool set, and a checklist |
| Skills | `skills/create-pr/`, `skills/security-audit/` | How to describe a multi-step workflow Copilot can run |
| Hooks | `hooks/quality-gates.json`, `hooks/scripts/` | How to run deterministic checks that the model cannot skip |
| Plugins | `plugins/github-copilot-helper/` | How to bundle and share skills and agents |

The best way to learn is to install the repo, then open each file and compare it with Copilot's behavior in your editor.

### Do I need to be an expert to use it?

No. You need a GitHub Copilot subscription, a terminal, and basic comfort with Git. Reading Markdown files is enough to start.

### What does it cost?

The repo is MIT licensed and free. Copilot itself needs a plan that includes the features you use. Check your plan, because availability of agents, skills, hooks, and plugins can differ between Copilot surfaces (VS Code, Copilot CLI, the cloud agent) and between plans.

## Understanding the Copilot features

### What are instructions?

Instructions are Markdown files that Copilot adds to its context so it follows your conventions.

- `.github/copilot-instructions.md` applies to every request in a repository. In this repo it comes from `instructions/base.md`.
- `*.instructions.md` files in `.github/instructions/` can be scoped to certain files with an `applyTo` glob, or loaded on demand from their `description`.

Example frontmatter:

```markdown
---
description: "Frontend guidelines for React, TypeScript, and CSS."
applyTo: "**/*.tsx,**/*.jsx,**/*.css"
---
```

### What is the difference between instructions and rules in this repo?

Both are instruction files to Copilot. The folders organize them differently:

- `instructions/` holds topic guidance such as testing, async code, CI/CD, and monorepos.
- `rules/` holds one coding standard per language (TypeScript, Java, Python) plus general and token-efficiency rules.

Rules install under `.github/instructions/rules/`.

### What are prompts?

Prompt files are reusable task templates. Each is a Markdown file with a `description`, installed as `.github/prompts/<name>.prompt.md`. In supported editors you run one by typing `/` and its name in Copilot Chat. This repo includes prompts for review, refactor, document, test, and performance.

Prompt files have no user-level location, so the global install skips them. Use a project install to get them.

### What are custom agents?

A custom agent is a Markdown file with YAML frontmatter (`name`, `description`, `tools`). It gives Copilot a focused persona with a checklist and a limited set of tools. For example, `code-reviewer` only has `read` and `search`, so it cannot edit your files.

This repo splits agents into two groups:

- Building blocks (`agents/building-blocks/`) do one job: `code-reviewer`, `test-writer`, `refactorer`, `documenter`, `debugger`, `performance-optimizer`, `formatter`.
- Orchestrators (`agents/orchestrators/`) make higher-level decisions. `architect` designs systems and hands the work to the building blocks.

### What are skills?

A skill is a folder containing a `SKILL.md` file that describes a multi-step workflow. Copilot reads the `description` and loads the skill when your request matches it, or you can call it directly. Examples here:

- `create-pr`: commit, push, and open a pull request
- `security-audit`: check for OWASP issues and leaked secrets
- `increase-coverage`: find under-tested files and generate tests
- `perf-audit`: audit a repository for performance hotspots
- `dev-workflow`: a test-driven development state machine

### What are hooks?

Hooks are scripts that run at fixed points in Copilot's loop. Unlike instructions, which the model may or may not follow, hooks always run. They are registered in `hooks/quality-gates.json`:

| Script | Event | Effect |
|--------|-------|--------|
| `session-context.sh` | `sessionStart` | Tells Copilot the current branch and number of uncommitted files |
| `lint-before-commit.sh` | `preToolUse` (`git commit`) | Blocks the commit if linting staged files fails |
| `test-before-push.sh` | `preToolUse` (`git push`) | Blocks the push if tests fail |
| `format-on-save.sh` | `postToolUse` (`edit`, `create`) | Formats files Copilot edits |

Hooks load from `.github/hooks/*.json` in the Copilot CLI and the cloud agent. They are not part of the plugin.

### When should I use an instruction, a prompt, an agent, a skill, or a hook?

| You want to... | Use |
|----------------|-----|
| Set standards that always apply | Instructions |
| Set standards for certain file types only | Path-specific instructions or rules (`applyTo`) |
| Re-run a task you type often | Prompt |
| Get a specialist with restricted tools | Agent |
| Run a multi-step procedure | Skill |
| Guarantee something happens (lint, test, format) | Hook |

### What is a plugin?

A plugin bundles skills and agents so they install with one command and update from a marketplace. The generated plugin lives in `plugins/github-copilot-helper/`, and `.github/plugin/marketplace.json` lists it. Instructions, rules, prompts, and hooks are not packaged, so use the installer for those.

## Installing and trying it

### How do I install it?

Always preview first with a dry run, which writes nothing:

```bash
# macOS / Linux
./install.sh -d /path/to/your/project
./install.sh /path/to/your/project

# Windows PowerShell
.\install.ps1 -DryRun -TargetPath "C:\path\to\your\project"
.\install.ps1 -TargetPath "C:\path\to\your\project"
```

### Should I install globally or per project?

- Global (`./install.sh -g`) installs to `~/.copilot/` once and applies to every project. Prompts are skipped.
- Project installs copy files into the project's `.github/` directory so they can be committed and shared with a team.

As a student, install into a throw-away folder first. For a safe global test, set `COPILOT_HOME=/tmp/x` before running `./install.sh -g`.

### Where do the files end up?

| Module | Project location | Global location (`~/.copilot/`) |
|--------|------------------|---------------------------------|
| `instructions/base.md` | `.github/copilot-instructions.md` | `copilot-instructions.md` |
| Other `instructions/*.md` | `.github/instructions/<name>.instructions.md` | `instructions/<name>.instructions.md` |
| `rules/*.md` | `.github/instructions/rules/<name>.instructions.md` | `instructions/rules/<name>.instructions.md` |
| `prompts/*.md` | `.github/prompts/<name>.prompt.md` | Not supported |
| `agents/**/<name>.md` | `.github/agents/<name>.agent.md` | `agents/<name>.agent.md` |
| `skills/<name>/` | `.github/skills/<name>/` | `skills/<name>/` |
| `hooks/` | `.github/hooks/` | `hooks/` |

### Can I install only some parts?

Yes. Use the modules option:

```bash
./install.sh -m "instructions,agents" /path/to/project
.\install.ps1 -Modules "instructions,agents" -TargetPath "C:\path\to\project"
```

### Will the installer overwrite my existing files?

Not unless you pass `-f` (`-Force` on Windows). Without it, existing files are kept.

### Does the installer delete anything?

No. It only copies files. To remove an install you must delete the files yourself, and that is where you can get hurt. See the next question.

### How do I uninstall safely?

Be careful with `rm -rf`. If the `cd` fails (for example because you left the placeholder path `/path/to/project` in the command), the delete commands that follow still run in whatever directory you are in. If that is a clone of this repo, you will delete its source folders.

Safer habits:

1. Run `pwd` and `ls` first to confirm where you are.
2. Chain with `&&` so the delete only runs if `cd` succeeds:

   ```bash
   cd /real/path/to/project/.github && rm -rf instructions prompts agents skills hooks && rm -f copilot-instructions.md
   ```

3. Prefer removing only the files the installer wrote, and review `git status` before committing.
4. If you deleted tracked files by mistake, `git restore .` recovers them as long as they were committed.

To remove the plugin, run `copilot plugin uninstall github-copilot-helper`.

### How do I install it as a plugin?

```bash
copilot plugin marketplace add kpassoubady/github-copilot-helper
copilot plugin install github-copilot-helper@github-copilot-helper
```

In VS Code or the Copilot app, add the repository as a marketplace from **Customize** and install `github-copilot-helper`.

### How do I know it worked?

- Check that the files from the table above exist under `.github/`.
- In Copilot Chat, ask a question in a file type covered by a rule (for example a `.tsx` file) and see whether the answer follows the guidance.
- Type `/` in chat to see the installed prompts.
- Select a custom agent from the agent picker.
- Run the hook test shown in the [troubleshooting section](#how-do-i-test-a-hook-without-running-copilot).

## Using it to learn

### Where should I start reading?

Follow this order, which goes from simplest to most advanced:

1. `instructions/base.md`: the simplest customization, a short list of project rules.
2. `rules/typescript.md` or `rules/python.md`: the same idea scoped with `applyTo`.
3. `prompts/review.md`: a reusable task.
4. `agents/building-blocks/code-reviewer.md`: a role with limited tools.
5. `skills/create-pr/SKILL.md`: a step-by-step workflow.
6. `hooks/quality-gates.json` and `hooks/scripts/lint-before-commit.sh`: guaranteed behavior.
7. `scripts/build-plugin.sh`: how skills and agents become a plugin.

### What exercises can I try?

1. **Before and after.** Ask Copilot to write a function in an empty project, install `rules/general.md`, and ask again. Compare the answers.
2. **Break a rule on purpose.** Edit `instructions/base.md` to say "always use `var`" and see how Copilot reacts. Then revert.
3. **Scope a rule.** Change an `applyTo` glob and check which files the rule affects.
4. **Write a prompt.** Add `prompts/explain.md` that explains selected code for a beginner, install it, and run it with `/explain`.
5. **Write an agent.** Create a read-only `mentor` agent with `read` and `search` tools that explains code but never edits it.
6. **Trigger a hook.** Make a staged file with a lint error and ask Copilot to commit it. The lint hook should deny the commit.
7. **Build a skill.** Write a `SKILL.md` for a workflow you repeat, such as updating a changelog.

### Why are there so many small files instead of one big one?

Copilot has limited context. Small, focused files let it load only what is relevant: path-specific rules load only for matching files, and skills load only when they match your request. This is also why the project's guidelines say to keep instructions concise.

### Why do agents list so few tools?

Least privilege. A reviewer that can only `read` and `search` cannot change your code by accident. Tool aliases used here are `read`, `search`, `edit`, `execute`, `agent`, `web`, and `todo`. Unrecognized names are ignored.

### Why does the repo avoid naming a model in agents?

Models change often and differ between plans. Shared templates therefore leave `model` and `reasoning-effort` unset, so each user's default applies. The `token-efficiency` rule explains how to pick a lighter or heavier model for the task.

### Are instructions guaranteed to be followed?

No. Instructions and prompts are guidance that the model can misread or ignore. When something must happen every time, such as linting before a commit, use a hook.

## Troubleshooting

### Copilot ignores my instructions. What should I check?

- Confirm the file is in the right location and has the right name (`copilot-instructions.md`, or `<name>.instructions.md`).
- For path-specific files, check that the `applyTo` glob matches the file you are editing.
- Check that your Copilot surface supports the feature (for example, prompt files are not available at user level).
- Keep instructions short. Very long files may be truncated or diluted.

### My prompts are missing after a global install.

That is expected. Prompt files have no user-level location, so the global install skips them. Run a project install instead.

### My hooks do nothing.

- Hooks need `bash`. On Windows, use Git Bash or WSL.
- The scripts need `jq` to read the event JSON. Without it, the commit and push gates still match on the raw payload, but the formatter does nothing.
- The tools they call (`eslint`, `ruff`, `prettier`, and so on) must be installed. Missing tools are skipped silently.
- Hook paths in `quality-gates.json` start with `.github/hooks/...`, so Copilot must run from the project root. The global install rewrites them to absolute paths.

### How do I test a hook without running Copilot?

Pipe a sample event into it:

```bash
echo '{"toolName":"bash","toolArgs":{"command":"git commit -m x"}}' | bash .github/hooks/scripts/lint-before-commit.sh
```

A blocking hook prints one JSON object with a `permissionDecision` and exits 0. A script that exits non-zero by accident also denies the tool call, so keep hook scripts defensive.

### I edited a skill or agent but the plugin did not change.

The plugin directory is generated. Run `./scripts/build-plugin.sh` and commit the result. Do not edit files under `plugins/` by hand.

### Markdown lint fails on my changes.

Run `npx markdownlint-cli2 "**/*.md"` and fix the reported lines. The rules are in `.markdownlint.json`, and ignored paths are in `.markdownlintignore`.

### I used older install instructions. What now?

Older versions wrote to `.github/copilot/` (project) and `~/.github-copilot/` (global), which Copilot never read. Re-run the installer, then delete those leftover folders by hand. The installer prints a note when it finds them.

## Contributing and going further

### Can I add my own content?

Yes. Drop files into the matching folder and follow the formats in [CONTRIBUTING.md](../CONTRIBUTING.md) and the README's "Adding New Customizations" section. Test with a dry run before opening a pull request. There are no automated tests, so the dry run is the main check.

### How should I write commit messages here?

Use Conventional Commits with a short subject, for example `docs: add student FAQ`. Common types are `feat`, `fix`, `docs`, `refactor`, and `chore`.

### Can I use this in my company or team?

Yes. It is MIT licensed, and the content avoids organization-specific references so any team can adopt it. Fork it and tailor the instructions and rules to your own standards.

### Where can I learn more?

- [README.md](../README.md): installation options, install locations, and the full file list
- [CONTRIBUTING.md](../CONTRIBUTING.md): how to add content
- [CHANGELOG.md](../CHANGELOG.md): what changed between versions
- [Custom agents reference](https://docs.github.com/en/copilot/reference/custom-agents-configuration): official agent file format
