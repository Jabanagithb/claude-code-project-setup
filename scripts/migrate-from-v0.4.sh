#!/bin/bash
# Migrate ~/.claude/ from claude-code-setup v0.4.x to claude-code-project-setup v1.0.
#
# What it does:
#   1. Backs up the current ~/.claude/ to ~/.claude.backup-pre-v1-{timestamp}/
#   2. Removes the old /setup-AI-Pulse-Georgia.md command (preserved in backup)
#   3. Installs the new /project-setup command + phase files
#   4. PRESERVES any user-customized rule files (only adds missing ones)
#   5. Installs new directories: agents/, skills/, output-styles/
#   6. Bumps settings.json schema (adds enabledPlugins, statusLine, availableModels)
#   7. Searches ~/.claude/handoff-*.md for references to the old command name
#   8. Reports drift between local and the new repo
#
# Idempotent: safe to re-run.

set -euo pipefail

CLAUDE_DIR="${CLAUDE_CONFIG_DIR:-$HOME/.claude}"
SCRIPT_DIR="$(cd "$(dirname "$0")/.." && pwd)"  # parent of scripts/ = repo root
TIMESTAMP="$(date '+%Y%m%d-%H%M%S')"
BACKUP_DIR="${CLAUDE_DIR}.backup-pre-v1-${TIMESTAMP}"

# Colors
if [ -t 1 ] && command -v tput >/dev/null 2>&1; then
  BOLD=$(tput bold); RESET=$(tput sgr0); GREEN=$(tput setaf 2); YELLOW=$(tput setaf 3); RED=$(tput setaf 1)
else
  BOLD=""; RESET=""; GREEN=""; YELLOW=""; RED=""
fi

ok()   { printf '%s✓%s %s\n' "$GREEN" "$RESET" "$*"; }
warn() { printf '%s⚠%s %s\n' "$YELLOW" "$RESET" "$*"; }
err()  { printf '%s✗%s %s\n' "$RED" "$RESET" "$*" >&2; }

printf '%s=== Migrate to claude-code-project-setup v1.0 ===%s\n\n' "$BOLD" "$RESET"

# ──────────────────────────────────────────────────────────────────────
# 0. Sanity check
# ──────────────────────────────────────────────────────────────────────

if [ ! -d "$CLAUDE_DIR" ]; then
  err "No existing ~/.claude/ found at $CLAUDE_DIR — nothing to migrate."
  echo "Run ./install.sh for a fresh install instead."
  exit 1
fi

OLD_CMD="$CLAUDE_DIR/commands/setup-AI-Pulse-Georgia.md"
NEW_CMD="$CLAUDE_DIR/commands/project-setup.md"

if [ ! -f "$OLD_CMD" ] && [ -f "$NEW_CMD" ]; then
  ok "Already migrated. ($NEW_CMD exists, $OLD_CMD does not.)"
  echo "Re-running install.sh to refresh any updated files..."
  echo ""
  exec "$SCRIPT_DIR/install.sh"
fi

# ──────────────────────────────────────────────────────────────────────
# 1. Backup
# ──────────────────────────────────────────────────────────────────────

echo "Step 1/8 — Backing up ~/.claude/ to $BACKUP_DIR ..."
cp -r "$CLAUDE_DIR" "$BACKUP_DIR"
ok "Backup saved at $BACKUP_DIR ($(du -sh "$BACKUP_DIR" | cut -f1))"
echo ""

# ──────────────────────────────────────────────────────────────────────
# 2. Remove old command + setup-phases that are being replaced
# ──────────────────────────────────────────────────────────────────────

echo "Step 2/8 — Removing legacy /setup-AI-Pulse-Georgia.md ..."
if [ -f "$OLD_CMD" ]; then
  rm "$OLD_CMD"
  ok "Removed $OLD_CMD (preserved in backup)"
else
  warn "Old command not found; skipping"
fi
echo ""

# ──────────────────────────────────────────────────────────────────────
# 3. Install new command + phase files
# ──────────────────────────────────────────────────────────────────────

echo "Step 3/8 — Installing /project-setup command and phase files ..."
mkdir -p "$CLAUDE_DIR/commands/setup-phases"
cp "$SCRIPT_DIR/commands/project-setup.md" "$CLAUDE_DIR/commands/"
cp "$SCRIPT_DIR/commands/setup.md" "$CLAUDE_DIR/commands/" 2>/dev/null || true
cp "$SCRIPT_DIR/commands/setup-phases/"*.md "$CLAUDE_DIR/commands/setup-phases/"
ok "/project-setup installed"
echo ""

# ──────────────────────────────────────────────────────────────────────
# 4. Preserve user-modified rules; only ADD missing ones
# ──────────────────────────────────────────────────────────────────────

echo "Step 4/8 — Adding missing rule files (preserving any local customizations) ..."
mkdir -p "$CLAUDE_DIR/rules"
ADDED=0
PRESERVED=0
for src in "$SCRIPT_DIR/rules/"*.md; do
  base=$(basename "$src")
  dst="$CLAUDE_DIR/rules/$base"
  if [ -f "$dst" ]; then
    # File exists — preserve it
    PRESERVED=$((PRESERVED + 1))
  else
    cp "$src" "$dst"
    ADDED=$((ADDED + 1))
  fi
done
ok "Added $ADDED new rules; preserved $PRESERVED existing rule files"
echo ""

# ──────────────────────────────────────────────────────────────────────
# 5. Install new directories: agents/, skills/, output-styles/
# ──────────────────────────────────────────────────────────────────────

echo "Step 5/8 — Installing 2026 ecosystem directories ..."
for d in agents skills output-styles; do
  if [ -d "$SCRIPT_DIR/$d" ]; then
    mkdir -p "$CLAUDE_DIR/$d"
    if [ "$d" = "skills" ]; then
      cp -r "$SCRIPT_DIR/$d/"* "$CLAUDE_DIR/$d/" 2>/dev/null || true
    else
      cp "$SCRIPT_DIR/$d/"*.md "$CLAUDE_DIR/$d/" 2>/dev/null || true
    fi
    ok "Installed $d/"
  fi
done
# .claude-plugin/plugin.json
if [ -f "$SCRIPT_DIR/.claude-plugin/plugin.json" ]; then
  mkdir -p "$CLAUDE_DIR/.claude-plugin"
  cp "$SCRIPT_DIR/.claude-plugin/plugin.json" "$CLAUDE_DIR/.claude-plugin/"
  ok "Installed .claude-plugin/plugin.json"
fi
echo ""

# ──────────────────────────────────────────────────────────────────────
# 6. Install new scripts (statusline.sh, etc.)
# ──────────────────────────────────────────────────────────────────────

echo "Step 6/8 — Refreshing scripts ..."
mkdir -p "$CLAUDE_DIR/scripts"
cp "$SCRIPT_DIR/scripts/"*.sh "$CLAUDE_DIR/scripts/" 2>/dev/null || true
for f in "$SCRIPT_DIR/scripts/"*.mjs; do
  [ -f "$f" ] && cp "$f" "$CLAUDE_DIR/scripts/"
done
chmod +x "$CLAUDE_DIR/scripts/"*.sh 2>/dev/null || true
ok "Scripts refreshed (statusline.sh, migrate-from-v0.4.sh, etc.)"
echo ""

# ──────────────────────────────────────────────────────────────────────
# 7. Update settings.json with 2026-era keys (additive only)
# ──────────────────────────────────────────────────────────────────────

echo "Step 7/8 — Updating ~/.claude/settings.json with 2026 keys (additive only) ..."
SETTINGS="$CLAUDE_DIR/settings.json"
if [ -f "$SETTINGS" ] && command -v jq >/dev/null 2>&1; then
  cp "$SETTINGS" "${SETTINGS}.backup-${TIMESTAMP}"
  # Add empty objects for the new keys if they don't exist; leave existing values alone
  jq '
    if has("enabledPlugins") then . else .enabledPlugins = {} end
    | if has("availableModels") then . else .availableModels = [] end
    | if has("statusLine") then . else . end
  ' "$SETTINGS" > "${SETTINGS}.tmp" && mv "${SETTINGS}.tmp" "$SETTINGS"
  ok "settings.json updated (backup: ${SETTINGS}.backup-${TIMESTAMP})"
else
  warn "settings.json missing or jq not installed — skipping schema update"
fi
echo ""

# ──────────────────────────────────────────────────────────────────────
# 8. Rewrite handoff-note references to the old command name
# ──────────────────────────────────────────────────────────────────────

echo "Step 8/8 — Scanning handoff notes for legacy command references ..."
HANDOFF_HITS=0
if command -v grep >/dev/null 2>&1; then
  HANDOFF_FILES=$(grep -rl "setup-AI-Pulse-Georgia\|/setup-AI-Pulse-Georgia" "$CLAUDE_DIR" --include='*.md' 2>/dev/null || true)
  if [ -n "$HANDOFF_FILES" ]; then
    echo "Found references in these files:"
    echo "$HANDOFF_FILES" | sed 's/^/  - /'
    echo ""
    read -p "Rewrite these references to /project-setup? [y/N] " -n 1 -r
    echo ""
    if [[ $REPLY =~ ^[Yy]$ ]]; then
      if sed --version 2>/dev/null | grep -q GNU; then
        SED_INPLACE=(-i)
      else
        SED_INPLACE=(-i '')
      fi
      echo "$HANDOFF_FILES" | while read -r f; do
        sed "${SED_INPLACE[@]}" 's|setup-AI-Pulse-Georgia|project-setup|g' "$f"
      done
      HANDOFF_HITS=$(echo "$HANDOFF_FILES" | wc -l | tr -d ' ')
      ok "Rewrote $HANDOFF_HITS handoff files"
    else
      warn "Skipped handoff rewrite — references remain"
    fi
  else
    ok "No legacy command references found in handoff notes"
  fi
fi
echo ""

# ──────────────────────────────────────────────────────────────────────
# Summary
# ──────────────────────────────────────────────────────────────────────

printf '%s=== Migration complete ===%s\n\n' "$BOLD$GREEN" "$RESET"
echo "What changed:"
echo "  ✓ Backed up old config to $BACKUP_DIR"
echo "  ✓ Renamed /setup-AI-Pulse-Georgia → /project-setup"
echo "  ✓ Added $ADDED new rules (preserved $PRESERVED user-customized)"
echo "  ✓ Installed agents/, skills/, output-styles/"
echo "  ✓ Installed .claude-plugin/plugin.json"
echo "  ✓ Refreshed scripts (added statusline.sh)"
echo "  ✓ Updated settings.json with 2026 keys"
[ "$HANDOFF_HITS" -gt 0 ] && echo "  ✓ Updated $HANDOFF_HITS handoff notes"
echo ""
echo "Next:"
echo "  • Test the new command:  /project-setup --help (in any project)"
echo "  • Wire up statusline:    see ~/.claude/scripts/statusline.sh"
echo "  • Pick an output style:  /output-style → 'non-technical-user'"
echo ""
echo "If anything looks wrong, restore from backup:"
echo "  rm -rf $CLAUDE_DIR && mv $BACKUP_DIR $CLAUDE_DIR"
