#!/usr/bin/env bash
#
# build-plugin.sh — Generate the Agent Plugins 1.0 plugin in plugins/github-copilot-helper/
# from the repo's skills/ and agents/ sources. Run after editing either, and commit the result.
#
# Included: skills, custom agents (com.github.copilot/agents/*.agent.md)
# Excluded: hooks and rules (not portable in the plugin format), agents with agent-scoped
#           `hooks:` frontmatter, and skills listed in SKIP_SKILLS.
#
# Usage: ./scripts/build-plugin.sh
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="$ROOT/plugins/github-copilot-helper"
SKIP_SKILLS=(install-github-copilot-helper)

rm -rf "$OUT"
mkdir -p "$OUT/skills" "$OUT/com.github.copilot/agents"

cat > "$OUT/plugin.json" <<'JSON'
{
  "$schema": "https://agent-plugins.org/schemas/1.0.0/plugin.schema.json",
  "name": "github-copilot-helper",
  "description": "Reusable GitHub Copilot skills and custom agents: code review, debugging, testing, refactoring, documentation, performance and security audits.",
  "author": { "name": "Kangeyan Passoubady" },
  "repository": "https://github.com/kpassoubady/github-copilot-helper",
  "license": "MIT",
  "keywords": ["copilot", "skills", "agents", "code-review", "testing"]
}
JSON

for dir in "$ROOT"/skills/*/; do
  name="$(basename "$dir")"
  [[ " ${SKIP_SKILLS[*]} " == *" $name "* ]] && continue
  cp -R "$dir" "$OUT/skills/$name"
done

while IFS= read -r -d '' file; do
  grep -q '^hooks:' "$file" && continue
  cp "$file" "$OUT/com.github.copilot/agents/$(basename "$file" .md).agent.md"
done < <(find "$ROOT/agents" -type f -name "*.md" -print0)

echo "Built $OUT"
find "$OUT" -type f | sed "s|$ROOT/||" | sort
