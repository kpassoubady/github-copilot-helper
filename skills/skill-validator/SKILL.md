---
name: skill-validator
description: Validate every skill under skills/ for frontmatter, self-containment, repo conventions, prose quality, and plugin sync. Use when adding or editing a skill, before committing skill changes, or when asked to audit the skills directory.
---

# Skill Validator

Audit each `skills/<name>/SKILL.md` in this repository before committing. Run it after adding or editing a skill, or when asked to audit the skills directory.

The repo rules live in `CLAUDE.md`, `CONTRIBUTING.md`, and `.github/instructions/repo-customization.instructions.md`. Read those files for the current rules. Do not rely on a copy of them in this skill.

## Scope

- No target given: audit every `skills/*/SKILL.md`.
- A skill name given: audit only `skills/<name>/SKILL.md`.
- A glob given (for example `security-*`): audit the matching directories.
- Do not audit `plugins/`. It is generated output. Dimension 6 checks it against the source.

## Preflight

Run `git status --short skills agents hooks instructions` before auditing.

If tracked source files show as deleted (`D`), stop and report them. Dimension 6 regenerates `plugins/` from the source, so an incomplete source would produce an incomplete plugin. Do not restore, reset, or discard those files without asking the user.

## Audit Dimensions

### 1. Frontmatter (10 pts, deduct 2 per failed check)

| Check | Requirement |
|-------|-------------|
| Delimiters | File opens and closes the YAML block with `---` on its own line |
| `name` | Present and identical to the directory name |
| `description` | Present on one line. Starts with an action word or role (Validate, Create, Scaffolds). Not vague ("Helps with...") |
| Trigger language | Contains "Use when" or an equivalent trigger phrase, so on-demand discovery works |
| Other fields | Only `name` and `description`, plus fields already used by existing skills (`argument-hint`, `agent`, `pass-full-context`, `pass-conversation-history`). Any other field is `needs decision` |

### 2. Self-Containment (pass/fail)

- Backtick paths such as `scripts/build-plugin.sh`, `hooks/quality-gates.json`, or `CLAUDE.md` must exist relative to the repo root. Placeholders (`<name>`, `path/to/file`) are ignored.
- Every other skill named in the text must have a matching `skills/<name>/SKILL.md`.
- No absolute paths (for example `/Users/` or `C:\`). Documented install targets such as `~/.copilot/` are allowed.
- No references to other repositories or to files that this repo does not contain.
- Lists and counts in the prose must match the list they describe.

### 3. Repo Conventions (pass/fail)

| Check | Requirement |
|-------|-------------|
| One concern | The skill covers one workflow. It does not mix unrelated guidance |
| Directory contents | `skills/<name>/` contains `SKILL.md`. Any other file must be justified inside the skill |
| README row | The Skills table in `README.md` has a `skills/<name>/SKILL.md` row with a one-line description. A missing or stale row is a fix |
| Tool names | Named tools use the aliases from `CLAUDE.md` (`read`, `search`, `edit`, `execute`, `agent`, `web`, `todo`) or generic descriptions. Unknown names are flagged |
| Editor neutrality | No reliance on `.claude/`, `.cursor/`, or another single editor's features unless the skill says so |
| Markdown lint | `npx markdownlint-cli2 "skills/<name>/SKILL.md"` passes with the repo's `.markdownlint.json` |

### 4. Prose Quality (deduction per occurrence)

Check the instructional prose only. Skip code blocks and sample output.

| Pattern | Deduction |
|---------|-----------|
| Em dash (`—`) or en dash (`–`) | Flag every occurrence |
| "Not just X but Y" or "It's not only X, it's Y" | Flag every occurrence |
| Hedging filler ("It's worth noting", "In essence", "Ultimately") | Flag every occurrence |
| Bold or italic used mid-paragraph for emphasis | Flag every occurrence |
| Exclamation marks in instructions | Flag every occurrence |
| AI vocabulary (delve, tapestry, landscape, robust, multifaceted, nuanced, comprehensive, bespoke, paramount, beacon, catalyst, unleash, embark, leverage, seamless) | Flag every occurrence |
| Robotic framing ("In this skill, we will", "Let's dive into") | Flag every occurrence |
| Horizontal rules (`---`) used as section dividers | Flag every occurrence |
| List abuse (two-item lists, bullets that are really paragraphs, lists that break up one argument) | Flag every occurrence |

Find dashes quickly with `grep -n -E '—|–' skills/<name>/SKILL.md`.

### 5. Cross-Editor and Plugin Portability (pass/fail)

- The skill does not depend on a host feature without saying so. Hooks, rules, and instructions are not packaged in the plugin (see the plugin section of `README.md`). If the skill relies on one of them, state that the plugin does not include it.
- The skill does not depend on a `commands/` file being installed.
- The skill works when installed per project or globally.

### 6. Plugin Sync and Lint (repo-wide, pass/fail)

- `install-github-copilot-helper` is excluded from the plugin on purpose (`SKIP_SKILLS` in `scripts/build-plugin.sh`). Its absence from `plugins/` is not a finding.
- After the preflight passes, run `./scripts/build-plugin.sh > /dev/null && git status --short plugins/`. Any change means the committed plugin was stale. Keep the regenerated output and report it.
- Run `npx markdownlint-cli2 "skills/**/*.md" "README.md"`. Report every finding under the owning skill.

## Validation Process

1. Run the preflight.
2. Build the list of skills in scope.
3. For each skill, read the file and check dimensions 1 through 5. Use `grep` for dash and AI-vocabulary checks, and `view` with a range for long files.
4. Run dimension 6 once for the repo.
5. Write the report.

## Fix Policy

- **Mechanical fixes** (a missing backtick, a stray dash, a `name` that does not match its directory, a missing README row): fix with a minimal edit.
- **Stale plugin**: regenerate with `./scripts/build-plugin.sh`, only after the preflight passes.
- **Prose anti-patterns**: rewrite the sentence in plain English. Keep the meaning.
- **Ambiguous cases** (a reference that may be external, an unknown frontmatter field, an extra bundled file): do not guess. Mark them `needs decision`.
- Do not create skills, folders, or copies unless the user asks.
- Do not delete content beyond what a flagged issue needs.

## Output Format

### Summary Table

| Skill | Frontmatter | Self-Contained | Conventions | Prose | Cross-Editor | Status |
|:------|:------------|:---------------|:------------|:------|:-------------|:-------|
| skill-name | 10/10 | pass | pass | 0 found | pass | clean |

Status is `clean`, `fixed`, or `needs decision`.

### Per-Skill Detail (only for skills that are not clean)

For each skill that is not clean, list every finding with its line number and the offending text. Then give the fix applied or the question for the user.

### Plugin and Lint

One line for dimension 6: plugin in sync or regenerated, and the markdownlint result.

### Final Tally

```
Audited: N skills
Clean: X
Fixed: Y
Needs decision: Z
```

## Tone

Precise and actionable. Every finding includes a line number and the offending text.
