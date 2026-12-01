#!/usr/bin/env bash
# Hook: sessionStart — inject the current git branch and working tree state as context
# Prints one JSON object with `additionalContext`; prints nothing outside a git repo
# or when jq is missing.

set -u
source "$(dirname "${BASH_SOURCE[0]}")/_common.sh"

command -v jq &>/dev/null || exit 0
BRANCH="$(git rev-parse --abbrev-ref HEAD 2>/dev/null)" || exit 0
CHANGED="$(git status --porcelain 2>/dev/null | wc -l | tr -d ' ')"

jq -nc --arg b "$BRANCH" --arg c "$CHANGED" \
  '{additionalContext: ("Current git branch: " + $b + ". Uncommitted changes: " + $c + " file(s).")}'

exit 0
