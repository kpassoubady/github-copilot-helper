#!/usr/bin/env bash
# Hook: postToolUse (matcher: edit|create) — auto-format files after Copilot edits them
# Reads the edited file path from the stdin event JSON and runs the matching formatter.
# Requires jq to read the path; without it the hook does nothing.

set -u
source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

FILE_PATH="$(hook_file_path)"

[[ -z "$FILE_PATH" || ! -f "$FILE_PATH" ]] && exit 0

case "$FILE_PATH" in
  *.js|*.jsx|*.ts|*.tsx|*.json|*.css|*.scss|*.html|*.md|*.yaml|*.yml)
    command -v prettier &>/dev/null && prettier --write "$FILE_PATH" >/dev/null 2>&1
    ;;
  *.py)
    command -v black &>/dev/null && black --quiet "$FILE_PATH" >/dev/null 2>&1
    ;;
  *.go)
    command -v gofmt &>/dev/null && gofmt -w "$FILE_PATH" >/dev/null 2>&1
    ;;
  *.rs)
    command -v rustfmt &>/dev/null && rustfmt "$FILE_PATH" >/dev/null 2>&1
    ;;
  *.java)
    command -v google-java-format &>/dev/null && google-java-format --replace "$FILE_PATH" >/dev/null 2>&1
    ;;
esac

exit 0
