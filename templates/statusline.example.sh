#!/bin/bash
# Example: minimal statusline showing only model + branch + context.
# Copy to ~/.claude/scripts/statusline.sh to use, then wire up in settings.json:
#
#   {
#     "statusLine": {
#       "type": "command",
#       "command": "~/.claude/scripts/statusline.sh",
#       "padding": 1,
#       "refreshInterval": 10
#     }
#   }

set -eu
INPUT=$(cat)

# Need jq
command -v jq >/dev/null 2>&1 || { printf 'no jq'; exit 0; }

MODEL=$(echo "$INPUT" | jq -r '.model.display_name // .model.id // "unknown"')
BRANCH=$(echo "$INPUT" | jq -r '.workspace.repo.branch // ""')
CTX=$(echo "$INPUT" | jq -r '.context_window.used_percentage // 0')

# Format
if [ -n "$BRANCH" ]; then
  printf '%s @ %s | ctx:%d%%' "$MODEL" "$BRANCH" "$CTX"
else
  printf '%s | ctx:%d%%' "$MODEL" "$CTX"
fi
