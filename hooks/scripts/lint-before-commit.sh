#!/usr/bin/env bash
# Hook: preToolUse (matcher: bash|powershell) — lint staged files before Copilot runs `git commit`
# Ignores every other command. Denies the tool call when a linter reports errors.
# Limitation: only files already staged when the hook runs are linted
# (e.g. `git add . && git commit` in one command is checked before the add).

set -u
source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

hook_command_matches 'git[[:space:]]+commit' || exit 0

STAGED=$(git diff --cached --name-only --diff-filter=ACM 2>/dev/null || true)
[[ -z "$STAGED" ]] && exit 0

ERRORS=0

while IFS= read -r file; do
  [[ ! -f "$file" ]] && continue

  case "$file" in
    *.js|*.jsx|*.ts|*.tsx)
      if command -v eslint &>/dev/null; then
        eslint --quiet "$file" >&2 || ERRORS=$((ERRORS + 1))
      fi
      ;;
    *.py)
      if command -v ruff &>/dev/null; then
        ruff check "$file" >&2 || ERRORS=$((ERRORS + 1))
      elif command -v flake8 &>/dev/null; then
        flake8 "$file" >&2 || ERRORS=$((ERRORS + 1))
      fi
      ;;
    *.go)
      if command -v golangci-lint &>/dev/null; then
        golangci-lint run "$file" >&2 || ERRORS=$((ERRORS + 1))
      fi
      ;;
  esac
done <<< "$STAGED"

if [[ $ERRORS -gt 0 ]]; then
  deny "Lint errors found in $ERRORS staged file(s). Fix them before committing."
fi

exit 0
