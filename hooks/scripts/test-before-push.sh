#!/usr/bin/env bash
# Hook: preToolUse (matcher: bash|powershell) — run tests before Copilot runs `git push`
# Ignores every other command. Denies the tool call when the test run fails.
# The wired timeout is long (see hooks/quality-gates.json) because tests are slow;
# a timed-out hook fails open and lets the push through.

set -u
source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

hook_command_matches 'git[[:space:]]+push' || exit 0

run_tests() {
  if [[ -f "package.json" ]]; then
    command -v npm &>/dev/null && npm test 2>&1
  elif [[ -f "pyproject.toml" || -f "setup.py" ]]; then
    command -v pytest &>/dev/null && pytest --quiet 2>&1
  elif [[ -f "go.mod" ]]; then
    command -v go &>/dev/null && go test ./... 2>&1
  elif [[ -f "Cargo.toml" ]]; then
    command -v cargo &>/dev/null && cargo test --quiet 2>&1
  elif [[ -f "pom.xml" ]]; then
    command -v mvn &>/dev/null && mvn test -q 2>&1
  else
    true
  fi
}

if ! OUTPUT="$(run_tests)"; then
  echo "$OUTPUT" >&2
  deny "Tests failed. Push blocked. Last output: $(printf '%s' "$OUTPUT" | tail -n 10)"
fi

exit 0
