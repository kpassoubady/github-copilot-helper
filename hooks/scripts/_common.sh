#!/usr/bin/env bash
# Shared helpers for Copilot hook scripts. Source this file; do not run it directly.
#
# Copilot delivers the hook event as JSON on stdin. Two payload shapes exist:
#   camelCase (events configured as `preToolUse`):  toolName, toolArgs
#   VS Code   (events configured as `PreToolUse`):  tool_name, tool_input
# toolArgs / tool_input may be an object or a JSON-encoded string. Both are handled.
#
# Scripts that source this must not exit non-zero by accident: a failing
# preToolUse command hook denies the tool call (fail-closed). Block deliberately
# with `deny`, which prints one JSON decision and exits 0.

HOOK_INPUT="$(cat 2>/dev/null || true)"

_jq_args='(.toolArgs // .tool_input // {}) | (if type == "string" then (. as $s | try fromjson catch {command: $s}) else . end)'

# Print the shell command of a bash/powershell tool call (empty if none).
hook_command() {
  if command -v jq &>/dev/null; then
    printf '%s' "$HOOK_INPUT" | jq -r "$_jq_args | (.command // .cmd // \"\")" 2>/dev/null || true
  else
    printf '%s' "$HOOK_INPUT"
  fi
}

# Print the file path of an edit/create tool call (empty if none or jq is missing).
hook_file_path() {
  command -v jq &>/dev/null || return 0
  printf '%s' "$HOOK_INPUT" | jq -r "$_jq_args | (.path // .file_path // .filePath // \"\")" 2>/dev/null || true
}

# Succeed when the tool call's shell command matches the extended regex $1.
hook_command_matches() {
  hook_command | grep -Eq "$1"
}

# Block the tool call with a reason shown to the agent, then exit 0.
deny() {
  local reason
  reason="$(printf '%s' "$1" | tr '\n\r\t' '   ' | tr -d '"\\')"
  printf '{"permissionDecision":"deny","permissionDecisionReason":"%s"}\n' "$reason"
  exit 0
}
