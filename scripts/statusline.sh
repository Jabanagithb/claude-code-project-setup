#!/bin/bash
# Claude Code statusline (v1.0)
#
# Reads session data JSON from stdin (provided by Claude Code) and prints a
# single-line status bar shown at the bottom of the terminal.
#
# Wire it up in ~/.claude/settings.json:
#   {
#     "statusLine": {
#       "type": "command",
#       "command": "~/.claude/scripts/statusline.sh",
#       "padding": 2,
#       "refreshInterval": 5
#     }
#   }
#
# Customize freely. See ~/.claude/templates/statusline.example.sh for alternates.

set -eu

# Read JSON from stdin
INPUT=$(cat)

# jq presence is required for parsing — if missing, render a minimal fallback
if ! command -v jq >/dev/null 2>&1; then
  printf '⚠ jq not installed — install with: brew install jq (mac) / apt install jq (linux)'
  exit 0
fi

# Helpers
get() { echo "$INPUT" | jq -r "$1 // empty"; }
get_num() { echo "$INPUT" | jq -r "$1 // 0"; }
truncate() { local s="$1" n="$2"; if [ "${#s}" -gt "$n" ]; then printf '%s…' "${s:0:$((n-1))}"; else printf '%s' "$s"; fi; }

# Colors (ANSI; cleared by Claude Code's bottom-bar renderer)
BOLD='\033[1m'
DIM='\033[2m'
RESET='\033[0m'
GREEN='\033[32m'
YELLOW='\033[33m'
RED='\033[31m'
CYAN='\033[36m'
MAGENTA='\033[35m'

# Extract fields
MODEL=$(get '.model.display_name')
MODEL_SHORT=$(echo "$MODEL" | sed -E 's/Claude (Opus|Sonnet|Haiku) ([0-9.]+)/\1 \2/')
[ -z "$MODEL_SHORT" ] && MODEL_SHORT=$(get '.model.id')

CWD=$(get '.workspace.current_dir')
CWD_BASE=$(basename "$CWD")

REPO=$(get '.workspace.repo.name')
BRANCH=$(get '.workspace.repo.branch')

CTX_USED=$(get_num '.context_window.used_percentage')
CTX_REMAIN=$((100 - CTX_USED))

COST=$(get_num '.cost.total_cost_usd')

PR_NUM=$(get '.pr.number')
PR_STATE=$(get '.pr.review_state')

EFFORT=$(get '.effort.level')

# Compose: each segment is separated by " │ "
SEGMENTS=()

# Model
SEGMENTS+=("$(printf '%b%s%b' "$BOLD$MAGENTA" "$MODEL_SHORT" "$RESET")")

# Effort (only if not default 'medium')
if [ -n "$EFFORT" ] && [ "$EFFORT" != "medium" ]; then
  SEGMENTS+=("$(printf '%bE:%s%b' "$DIM" "$EFFORT" "$RESET")")
fi

# Repo + branch
if [ -n "$REPO" ] && [ -n "$BRANCH" ]; then
  SEGMENTS+=("$(printf '%b%s%b@%b%s%b' "$CYAN" "$REPO" "$RESET" "$BOLD$CYAN" "$(truncate "$BRANCH" 20)" "$RESET")")
elif [ -n "$BRANCH" ]; then
  SEGMENTS+=("$(printf '%b%s%b' "$BOLD$CYAN" "$BRANCH" "$RESET")")
elif [ -n "$CWD_BASE" ]; then
  SEGMENTS+=("$(printf '%b%s%b' "$DIM" "$CWD_BASE" "$RESET")")
fi

# PR info
if [ -n "$PR_NUM" ] && [ "$PR_NUM" != "0" ]; then
  case "$PR_STATE" in
    APPROVED)         pr_color="$GREEN"; pr_icon="✓" ;;
    CHANGES_REQUESTED) pr_color="$RED"; pr_icon="✗" ;;
    PENDING|"")       pr_color="$YELLOW"; pr_icon="●" ;;
    *)                pr_color="$DIM"; pr_icon="○" ;;
  esac
  SEGMENTS+=("$(printf '%bPR#%s %s%b' "$pr_color" "$PR_NUM" "$pr_icon" "$RESET")")
fi

# Context usage
if [ "$CTX_USED" -ge 75 ]; then
  ctx_color="$RED"
elif [ "$CTX_USED" -ge 50 ]; then
  ctx_color="$YELLOW"
else
  ctx_color="$GREEN"
fi
SEGMENTS+=("$(printf '%bctx:%d%%%b' "$ctx_color" "$CTX_USED" "$RESET")")

# Cost (only show if >$0)
if [ -n "$COST" ] && [ "$(echo "$COST > 0" | bc 2>/dev/null || echo 0)" = "1" ]; then
  SEGMENTS+=("$(printf '%b\$%.2f%b' "$DIM" "$COST" "$RESET")")
fi

# Join with " │ "
SEP=" │ "
FIRST=1
for seg in "${SEGMENTS[@]}"; do
  [ "$FIRST" = "1" ] && FIRST=0 || printf '%s' "$SEP"
  printf '%b' "$seg"
done
