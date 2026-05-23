#!/bin/bash
# Claude Code Project Setup — Classic Installer (v1.0.0)
#
# Copies rules, commands, hooks, agents, skills, output-styles, templates,
# scripts, and archived bootstrap-templates into ~/.claude/.
#
# This script is for users on Claude Code < 2.0 or anyone preferring the
# classic install. For Claude Code 2.0+, the recommended path is:
#
#   /plugin marketplace add github.com/Jabanagithb/claude-code-project-setup
#   /plugin install claude-code-project-setup
#
# That gives you marketplace-managed updates and plugin scoping. install.sh
# stays in lockstep with the plugin manifest so the result is equivalent.

set -euo pipefail

CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
VERSION="1.0.0"

# Color helpers (POSIX, fall back gracefully)
if [ -t 1 ] && command -v tput >/dev/null 2>&1; then
  BOLD=$(tput bold); RESET=$(tput sgr0); GREEN=$(tput setaf 2); YELLOW=$(tput setaf 3); BLUE=$(tput setaf 4)
else
  BOLD=""; RESET=""; GREEN=""; YELLOW=""; BLUE=""
fi

say()  { printf '%s\n' "$*"; }
ok()   { printf '%s✓%s %s\n' "$GREEN" "$RESET" "$*"; }
warn() { printf '%s⚠%s %s\n' "$YELLOW" "$RESET" "$*"; }
hr()   { printf '%s\n' "─────────────────────────────────────────────"; }

# ──────────────────────────────────────────────────────────────────────
# Pre-flight
# ──────────────────────────────────────────────────────────────────────

say ""
printf '%s=== Claude Code Project Setup — Installer (v%s) ===%s\n' "$BOLD" "$VERSION" "$RESET"
say ""

# Ensure ~/.claude exists
if [ ! -d "$CLAUDE_DIR" ]; then
  say "Creating $CLAUDE_DIR..."
  mkdir -p "$CLAUDE_DIR"
fi

# Detect Claude Code version (best-effort — runs whatever is on PATH)
if command -v claude >/dev/null 2>&1; then
  CC_VERSION=$(claude --version 2>/dev/null | awk '{print $NF}' || echo "unknown")
  say "Detected Claude Code version: $CC_VERSION"
else
  CC_VERSION="unknown"
  warn "Claude Code CLI not on PATH. Install will still copy files, but you may want to install Claude Code first: https://docs.claude.com/en/docs/claude-code"
fi
say ""

# ──────────────────────────────────────────────────────────────────────
# Backup
# ──────────────────────────────────────────────────────────────────────

BACKUP_DIR="$CLAUDE_DIR/backup-$(date '+%Y%m%d-%H%M%S')"
NEEDS_BACKUP=false

for dir in rules commands scripts hooks agents skills output-styles; do
  if [ -d "$CLAUDE_DIR/$dir" ] && [ -n "$(ls -A "$CLAUDE_DIR/$dir" 2>/dev/null || true)" ]; then
    NEEDS_BACKUP=true
    break
  fi
done

if [ "$NEEDS_BACKUP" = true ]; then
  say "Backing up existing config to $BACKUP_DIR..."
  mkdir -p "$BACKUP_DIR"
  for dir in rules commands scripts hooks agents skills output-styles templates; do
    if [ -d "$CLAUDE_DIR/$dir" ]; then
      cp -r "$CLAUDE_DIR/$dir" "$BACKUP_DIR/" 2>/dev/null || true
    fi
  done
  ok "Backup saved at $BACKUP_DIR"
  say ""
fi

# ──────────────────────────────────────────────────────────────────────
# Helper: file counter
# ──────────────────────────────────────────────────────────────────────

count_files() {
  local dir="$1" name="${2:-*}"
  [ -d "$dir" ] || { echo 0; return; }
  find "$dir" -maxdepth 1 -name "$name" -type f 2>/dev/null | wc -l | tr -d ' '
}

count_dirs() {
  local dir="$1"
  [ -d "$dir" ] || { echo 0; return; }
  find "$dir" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | wc -l | tr -d ' '
}

# ──────────────────────────────────────────────────────────────────────
# Install: rules/
# ──────────────────────────────────────────────────────────────────────

say "Installing rules..."
mkdir -p "$CLAUDE_DIR/rules"
cp "$SCRIPT_DIR"/rules/*.md "$CLAUDE_DIR/rules/"
RULE_COUNT=$(count_files "$CLAUDE_DIR/rules" "*.md")
ok "$RULE_COUNT rule files installed"

# ──────────────────────────────────────────────────────────────────────
# Install: commands/ (top-level + setup-phases/)
# ──────────────────────────────────────────────────────────────────────

say "Installing /project-setup command + phase files..."
mkdir -p "$CLAUDE_DIR/commands/setup-phases"
cp "$SCRIPT_DIR"/commands/*.md "$CLAUDE_DIR/commands/"
cp "$SCRIPT_DIR"/commands/setup-phases/*.md "$CLAUDE_DIR/commands/setup-phases/"
PHASE_COUNT=$(count_files "$CLAUDE_DIR/commands/setup-phases" "*.md")
ok "/project-setup command + $PHASE_COUNT phase files installed"

# ──────────────────────────────────────────────────────────────────────
# Install: agents/
# ──────────────────────────────────────────────────────────────────────

if [ -d "$SCRIPT_DIR/agents" ]; then
  say "Installing subagents..."
  mkdir -p "$CLAUDE_DIR/agents"
  cp "$SCRIPT_DIR"/agents/*.md "$CLAUDE_DIR/agents/" 2>/dev/null || true
  AGENT_COUNT=$(count_files "$CLAUDE_DIR/agents" "*.md")
  ok "$AGENT_COUNT subagents installed"
fi

# ──────────────────────────────────────────────────────────────────────
# Install: skills/
# ──────────────────────────────────────────────────────────────────────

if [ -d "$SCRIPT_DIR/skills" ]; then
  say "Installing skills..."
  mkdir -p "$CLAUDE_DIR/skills"
  cp -r "$SCRIPT_DIR"/skills/* "$CLAUDE_DIR/skills/" 2>/dev/null || true
  SKILL_COUNT=$(count_dirs "$CLAUDE_DIR/skills")
  ok "$SKILL_COUNT skills installed"
fi

# ──────────────────────────────────────────────────────────────────────
# Install: output-styles/
# ──────────────────────────────────────────────────────────────────────

if [ -d "$SCRIPT_DIR/output-styles" ]; then
  say "Installing output styles..."
  mkdir -p "$CLAUDE_DIR/output-styles"
  cp "$SCRIPT_DIR"/output-styles/*.md "$CLAUDE_DIR/output-styles/" 2>/dev/null || true
  OS_COUNT=$(count_files "$CLAUDE_DIR/output-styles" "*.md")
  ok "$OS_COUNT output styles installed"
fi

# ──────────────────────────────────────────────────────────────────────
# Install: scripts/
# ──────────────────────────────────────────────────────────────────────

say "Installing scripts..."
mkdir -p "$CLAUDE_DIR/scripts"
cp "$SCRIPT_DIR"/scripts/*.sh "$CLAUDE_DIR/scripts/" 2>/dev/null || true
for f in "$SCRIPT_DIR"/scripts/*.mjs; do
  [ -f "$f" ] && cp "$f" "$CLAUDE_DIR/scripts/"
done
chmod +x "$CLAUDE_DIR/scripts/"*.sh 2>/dev/null || true
SH_COUNT=$(count_files "$CLAUDE_DIR/scripts" "*.sh")
MJS_COUNT=$(count_files "$CLAUDE_DIR/scripts" "*.mjs")
ok "$SH_COUNT shell + $MJS_COUNT node scripts installed"

# ──────────────────────────────────────────────────────────────────────
# Install: hooks/ (baseline + Windows variant + reference gallery)
# ──────────────────────────────────────────────────────────────────────

if [ -d "$SCRIPT_DIR/hooks" ]; then
  say "Installing hooks..."
  mkdir -p "$CLAUDE_DIR/hooks/reference"
  for f in settings-hooks.json settings-hooks.windows.json README.md; do
    [ -f "$SCRIPT_DIR/hooks/$f" ] && cp "$SCRIPT_DIR/hooks/$f" "$CLAUDE_DIR/hooks/"
  done
  if [ -d "$SCRIPT_DIR/hooks/reference" ]; then
    cp "$SCRIPT_DIR/hooks/reference/"*.json "$CLAUDE_DIR/hooks/reference/" 2>/dev/null || true
  fi
  REF_COUNT=$(count_files "$CLAUDE_DIR/hooks/reference" "*.json")
  ok "Baseline hooks + $REF_COUNT reference hooks installed"
  warn "Hooks are NOT auto-wired into settings.json. See ~/.claude/hooks/README.md for activation."
fi

# ──────────────────────────────────────────────────────────────────────
# Install: templates/
# ──────────────────────────────────────────────────────────────────────

if [ -d "$SCRIPT_DIR/templates" ]; then
  say "Installing templates..."
  mkdir -p "$CLAUDE_DIR/templates"
  cp "$SCRIPT_DIR/templates/"* "$CLAUDE_DIR/templates/" 2>/dev/null || true
  TPL_COUNT=$(find "$CLAUDE_DIR/templates" -maxdepth 1 -type f 2>/dev/null | wc -l | tr -d ' ')
  ok "$TPL_COUNT template files installed"
fi

# ──────────────────────────────────────────────────────────────────────
# Install: archive/bootstrap-templates/
# ──────────────────────────────────────────────────────────────────────

if [ -d "$SCRIPT_DIR/archive/bootstrap-templates" ]; then
  say "Installing archived bootstrap templates..."
  mkdir -p "$CLAUDE_DIR/archive/bootstrap-templates"
  cp -r "$SCRIPT_DIR"/archive/bootstrap-templates/* "$CLAUDE_DIR/archive/bootstrap-templates/"
  TEMPLATE_COUNT=$(count_dirs "$CLAUDE_DIR/archive/bootstrap-templates")
  ok "$TEMPLATE_COUNT archived templates installed (used by Phase 2 fallback)"
fi

# ──────────────────────────────────────────────────────────────────────
# Install: .claude-plugin/plugin.json (for users who want to register
# this directory as a plugin via /plugin install ./path/to/repo)
# ──────────────────────────────────────────────────────────────────────

if [ -f "$SCRIPT_DIR/.claude-plugin/plugin.json" ]; then
  say "Installing plugin manifest..."
  mkdir -p "$CLAUDE_DIR/.claude-plugin"
  cp "$SCRIPT_DIR/.claude-plugin/plugin.json" "$CLAUDE_DIR/.claude-plugin/"
  ok "Plugin manifest available at $CLAUDE_DIR/.claude-plugin/plugin.json"
fi

# ──────────────────────────────────────────────────────────────────────
# Summary
# ──────────────────────────────────────────────────────────────────────

say ""
hr
printf '%s✓ Installation complete%s\n' "$BOLD$GREEN" "$RESET"
hr
say ""
say "Installed under: $CLAUDE_DIR"
say ""
printf '%sNext steps:%s\n' "$BOLD" "$RESET"
say ""
printf '  1. Open Claude Code in any project directory.\n'
printf '  2. Run %s/project-setup%s (optionally followed by a project name).\n' "$BOLD" "$RESET"
say ""
printf '%sOptional setup:%s\n' "$BOLD" "$RESET"
say ""
printf '  • Wire up baseline hooks (recommended):\n'
printf '      %sjq -s '"'"'.[0] * .[1]'"'"' ~/.claude/settings.json ~/.claude/hooks/settings-hooks.json > /tmp/m.json && mv /tmp/m.json ~/.claude/settings.json%s\n' "$BLUE" "$RESET"
printf '  • Activate the statusline:\n'
printf '      Add %s"statusLine": { "type": "command", "command": "~/.claude/scripts/statusline.sh" }%s to ~/.claude/settings.json\n' "$BLUE" "$RESET"
printf '  • Pick an output style:\n'
printf '      Run %s/output-style%s in Claude Code and choose "non-technical-user"\n' "$BLUE" "$RESET"
say ""
printf '%sMaintenance:%s\n' "$BOLD" "$RESET"
say ""
printf '  • Verify local install is in sync with this repo:\n'
printf '      %s~/.claude/scripts/verify-local-sync.sh%s\n' "$BLUE" "$RESET"
printf '  • Validate the install (7 health checks):\n'
printf '      %s~/.claude/scripts/validate-install.sh%s\n' "$BLUE" "$RESET"
say ""
printf '%sDocumentation:%s https://github.com/Jabanagithb/claude-code-project-setup\n' "$BOLD" "$RESET"
say ""
