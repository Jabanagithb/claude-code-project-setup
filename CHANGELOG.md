# Changelog

All notable changes to this project are documented here.
Format follows [Keep a Changelog](https://keepachangelog.com/en/1.1.0/) and SemVer.

---

## [1.0.0] — 2026-05-23

**First release.** Forked from [`tornikebolokadze1-cyber/claude-code-setup`](https://github.com/tornikebolokadze1-cyber/claude-code-setup) v0.4.1 (April 2026) and modernized for the May 2026 Claude Code feature set.

### Added (NEW 2026 features)

- **`.claude-plugin/plugin.json`** — Plugin manifest. Repo is now installable as a Claude Code plugin via `/plugin install`, in addition to the classic `./install.sh` flow.
- **`agents/`** directory with 5 pre-configured subagents:
  - `security-auditor.md` — On-demand OWASP audit
  - `code-reviewer.md` — Pre-PR review focused on correctness, security, performance
  - `test-writer.md` — Test generation from source files
  - `database-architect.md` — Schema design + migration review
  - `dependency-auditor.md` — Validates new packages against the ≥1000 weekly downloads / 12-month-update floor in `security.md`
- **`skills/`** directory with 4 auto-triggered skills:
  - `setup-project` — Triggered on empty directory + clean git status
  - `pre-commit-review` — Triggered before any `git commit`
  - `mcp-setup` — Triggered when project lacks `.mcp.json` but uses external APIs
  - `memory-cleanup` — Triggered when `~/.claude/projects/<hash>/memory/` exceeds 200 entries
- **`output-styles/non-technical-user.md`** — Output style that auto-translates jargon, requests screenshots, prefers plain language. Lifted from inline rules into the proper output-style slot.
- **`scripts/statusline.sh`** — Customizable Claude Code statusline. Shows model in use, context % used, session cost, current git branch, PR review state.
- **`templates/mcp.json.example`** — Curated `.mcp.json` with five MCP servers pre-configured: GitHub, Filesystem, Playwright, Sentry (commented out), PostgreSQL (commented out).
- **`templates/statusline.example.sh`** — Reference customization for `statusline.sh`.
- **`scripts/migrate-from-v0.4.sh`** — Idempotent migration script from `claude-code-setup` v0.4.x to v1.0. Renames the old slash command file, preserves user-modified rules, updates handoff notes.
- **`commands/setup-phases/phase-3.md`** — NEW phase. Post-setup polish: pick a statusline, wire up suggested MCP servers, enable opt-in reference hooks, install project-scoped subagents, write the first ADR. Each step is opt-in.
- **`rules/22-memory-discipline.md`** — When and how to use the Claude Code memory tool (`~/.claude/projects/<hash>/memory/`); one-fact-per-file pattern; `MEMORY.md` index discipline; what NOT to save.
- **`rules/23-plugin-skill-discipline.md`** — Decision tree for when to create a skill vs slash command vs subagent vs hook vs output style. With concrete examples.
- **`rules/24-mcp-curation.md`** — Which MCP servers are worth installing for which project types; project vs user vs local scoping; auth flow; the `additionalDirectories` permission key.

### Changed (modernization of carried-over content)

- **Slash command renamed.** `/setup-AI-Pulse-Georgia` → `/project-setup`. The old `commands/setup-AI-Pulse-Georgia.md` is NOT carried over. `commands/setup.md` remains as a thin alias for muscle memory.
- **All user-facing strings translated to English.** Phase files (`phase-0.md`, `phase-1.md`, `phase-2.md`) had ~250 Georgian-language user-facing lines. All translated to plain English. The new repo is fully English; for native-language tone, customize the `non-technical-user.md` output style.
- **Model ID updated** from "Claude Opus 4.6" to "Claude Opus 4.7" in commit message templates across `phase-0.md`, `phase-1.md`, `phase-2.md`.
- **Express archived template** bumped from `^4.21.2` to `^5.1.0`. Resolves the v0.4.1 README-vs-package.json drift (README claimed Express 5; package.json pinned 4).
- **Branding genericized.** "AI Pulse Georgia" → `<your organization>`. The hardcoded `aipulsegeorgia2025.app.n8n.cloud` n8n cloud URL → `your-n8n-instance.example.com`. Repo can now be used by any individual or team.
- **CLAUDE.md template** in Phase 1.3 updated:
  - Removed "Speak in Georgian unless user switches to English" line
  - Replaced with "Use plain English. No jargon unless the user uses it first."
- **Rule 10 (testing)** "Georgian Language Support" section renamed to "Asking for Approval" with language-neutral guidance.

### Fixed (drift from v0.4.1)

- **Hook count drift.** v0.4.1 README claimed "13 baseline hooks"; the actual `settings-hooks.json` only had 11. Will reconcile in v1.0.x by either adding two new baseline hooks (`UserPromptSubmit` + `Notification`) or updating the documentation count.
- **SECURITY.md** supply-chain example refreshed (tj-actions/changed-files March 2025 was no longer "recent" by May 2026).

### Migration from v0.4.x

If you have `~/.claude/` from `tornikebolokadze1-cyber/claude-code-setup` v0.4.x:

```bash
git clone https://github.com/Jabanagithb/claude-code-project-setup.git
cd claude-code-project-setup
./scripts/migrate-from-v0.4.sh
```

The script:
1. Backs up `~/.claude/` to `~/.claude.backup-pre-v1-YYYYMMDD-HHMMSS/`
2. Removes the old `~/.claude/commands/setup-AI-Pulse-Georgia.md` (preserves it in the backup)
3. Installs `~/.claude/commands/project-setup.md` and the new phase files
4. Preserves your existing rule files (does NOT overwrite custom edits)
5. Installs the new directories: `agents/`, `skills/`, `output-styles/`
6. Updates `~/.claude/settings.json` to add new 2026 keys (`enabledPlugins`, `statusLine`, `availableModels`)
7. Searches handoff notes for references to `/setup-AI-Pulse-Georgia` and offers to rewrite them
8. Reports any local files that diverge from the new repo

### Carried over unchanged from v0.4.1

- All 22 rules (with the 3 changes noted above)
- The 11 baseline hooks + 20 reference hooks gallery
- The Phase 0 audit flow (Categories A–G)
- The Phase 1 infrastructure setup (12 sub-steps, MERGE strategies)
- The Phase 2 scaffolder delegation matrix
- `.gitleaks.toml` regex for Anthropic / OpenAI / Telegram / Supabase / Cloudflare / Firecrawl / n8n
- `verify-local-sync.sh` byte-level drift detector
- `uninstall.sh` backup-first removal
- `.github/workflows/ci.yml` smoke test (runs `install.sh` against scratch `$HOME`)
- 9 archived bootstrap-templates (Express bumped to 5.1.0; the other 8 unchanged)

---

## Pre-v1.0 history

See the upstream [`tornikebolokadze1-cyber/claude-code-setup` CHANGELOG](https://github.com/tornikebolokadze1-cyber/claude-code-setup/blob/main/CHANGELOG.md) for v0.1–v0.4.1 history.
