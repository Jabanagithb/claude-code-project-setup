# Claude Code Project Setup

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)
[![Version](https://img.shields.io/badge/version-1.0.0-blue.svg)](CHANGELOG.md)
[![Claude Code](https://img.shields.io/badge/Claude_Code-2.0%2B-purple.svg)](https://docs.claude.com/en/docs/claude-code)
[![Plugin](https://img.shields.io/badge/Plugin-Ready-green.svg)](.claude-plugin/plugin.json)

> A complete, production-grade configuration layer for [Claude Code](https://docs.claude.com/en/docs/claude-code) (May 2026 edition).
> Built as a Claude Code **plugin** with a fallback `install.sh` for non-plugin setups.

**This is not a CLI tool.** It's a configuration layer that lives in `~/.claude/` and gives Claude Code:

- A `/project-setup` slash command that bootstraps any new or existing project in under a minute
- **24 production rules** covering security, testing, communication, scope control, code standards (TS / Python / Go / Rust / Swift), observability, API versioning, plugin discipline, MCP curation
- **5 pre-configured subagents** for security audit, code review, test writing, database design, dependency review
- **4 auto-triggered skills** for setup, pre-commit review, MCP wiring, memory cleanup
- **1 output style** for non-technical users (plain language, screenshots, no jargon)
- **11 baseline hooks** (audit log, dev-server tmux, destructive-command blocker, auto-format, lint, secret scan, sensitive-file guard, file backup, console.log detector, TypeScript check, session metrics) + **20 reference hooks** opt-in
- A curated **`.mcp.json` template** with GitHub, Filesystem, Playwright, Sentry, PostgreSQL servers pre-configured
- A customizable **statusline** showing model, context %, cost, branch, PR state
- A community **scaffolder-delegation matrix** that runs `npx create-next-app@latest`, `cookiecutter`, `npm create vite@latest`, `npm create cloudflare@latest` and layers Claude Code conventions on top

---

## Why this exists

Every time you start a new project with Claude Code, you start from zero:

- No security rules — Claude can write hardcoded secrets, skip input validation
- No safety net — Claude can `rm -rf`, force-push, or change 50 files at once
- No coding standards — inconsistent code across projects
- No testing — changes ship without verification
- No structure — every project is organized differently

Install this once. Every project gets production infrastructure from day one.

## How it differs from built-in `/init`

| Feature | Built-in `/init` | `/project-setup` (this repo) |
|---|---|---|
| Creates CLAUDE.md | ✅ Empty template | ✅ Stack-specific, populated |
| `.claude/` setup | ⚠️ `settings.json` skeleton only | ✅ Full: rules/, settings.json, settings.local.json, handoff template |
| Security rules (OWASP) | ❌ | ✅ All 10 categories + numerical thresholds (bcrypt 12+, TLS 1.2+, 5 login/min, 90-day rotation) |
| Testing setup | ❌ | ✅ Auto-triggers, unit/integration/e2e structure, Playwright visual checks |
| GitHub workflows | ❌ | ✅ ci.yml, dependabot.yml, CODEOWNERS, issue/PR templates |
| Tech-stack detection | ❌ | ✅ Phase 0 audits 7 categories |
| Scaffolder delegation | ❌ | ✅ create-next-app, cookiecutter, create-vite, create-cloudflare |
| Idea-to-stack consultation | ❌ | ✅ Phase 2: signal detection → up to 3 follow-up Qs → matrix |
| Hooks pre-wired | ❌ | ✅ 11 baseline + 20 reference gallery |
| Pre-built subagents | ❌ | ✅ 5 (security, code review, tests, DB, deps) |
| Auto-triggered skills | ❌ | ✅ 4 (setup, pre-commit, mcp-setup, memory-cleanup) |
| Output style | ❌ | ✅ `non-technical-user` |
| Custom statusline | ❌ | ✅ Bundled |
| Curated MCP config | ❌ | ✅ 5 servers pre-configured |
| Plugin-installable | ❌ | ✅ `/plugin install` |
| Existing-project audit | ❌ | ✅ MERGE_APPEND / DEEP_MERGE / SKIP_IF_EXISTS strategies |

`/project-setup` does roughly 30× the work of `/init`. It does not replace `/init`; for a new project you'd just use `/project-setup` instead.

---

## Two ways to install

### 1. As a Claude Code plugin (recommended, May 2026+)

```bash
# Add this repo as a marketplace
/plugin marketplace add github.com/Jabanagithb/claude-code-project-setup

# Install
/plugin install claude-code-project-setup

# Verify
/plugin list
```

Plugin distribution gives you automatic updates, plugin scoping (project vs user), and no local clone to maintain.

### 2. Classic install (works on any Claude Code version)

```bash
git clone https://github.com/Jabanagithb/claude-code-project-setup.git
cd claude-code-project-setup
./install.sh
```

`install.sh` copies the rules, commands, agents, skills, hooks, scripts, templates, and archived bootstrap-templates into `~/.claude/`. Your existing config is backed up automatically to `~/.claude/backup-YYYYMMDD-HHMMSS/`.

---

## Using `/project-setup`

After install, open Claude Code in any directory (empty or existing):

```
/project-setup my-cool-app
```

(Project name is optional — `/project-setup` will ask or auto-derive from the directory.)

This runs in **four phases**:

### Phase 0 — Project Analysis
Detects whether you're in a new empty directory or an existing project. For existing projects, runs a 7-category audit (Git, `.claude/`, `.github/`, root config, project structure, IDE config, tech-stack detection) and shows you exactly what's missing before touching anything.

### Phase 1 — Infrastructure Setup
Creates `CLAUDE.md`, `.claude/` (with rules, settings, handoff template), `.github/` (workflows, dependabot, templates), `.vscode/`, `src/`, `tests/`, `docs/`, root config files, and `.mcp.json`. Twelve sub-steps. For existing projects, uses non-destructive merge strategies.

### Phase 2 — Idea & Tech Stack
Conversational. Asks what you want to build, detects signals from the description, asks up to 3 follow-up questions, then either auto-selects a stack from the matrix or lets you choose. Confirms before generating any code. Delegates to community scaffolders (`npx create-next-app@latest`, `cookiecutter`, `npm create vite@latest`, `npm create cloudflare@latest`). For niche stacks without mature scaffolders (AI agent, Telegram bot, n8n workflow, hybrid code+n8n), copies from `~/.claude/archive/bootstrap-templates/`.

### Phase 3 — Post-Setup Polish
After your project is bootstrapped, this phase offers optional enhancements: pick a Claude Code statusline, wire up suggested MCP servers, enable optional reference hooks (TDD gate, plan gate, secret scanner), install project-scoped subagents, write the first ADR.

---

## What's in this repo

```
claude-code-project-setup/
├── .claude-plugin/
│   └── plugin.json           ← Plugin manifest (Claude Code 2.0+)
├── .github/                  ← CI, dependabot, issue/PR templates
├── agents/                   ← 5 pre-configured subagents
│   ├── security-auditor.md
│   ├── code-reviewer.md
│   ├── test-writer.md
│   ├── database-architect.md
│   └── dependency-auditor.md
├── archive/
│   └── bootstrap-templates/  ← 9 archived starter templates (used by Phase 2
│                                only when no community scaffolder exists)
├── commands/
│   ├── project-setup.md      ← The /project-setup command
│   ├── setup.md              ← Deprecated alias
│   └── setup-phases/         ← Phase 0, 1, 2, 3 instruction files
├── hooks/
│   ├── settings-hooks.json         ← 11 baseline hooks (POSIX)
│   ├── settings-hooks.windows.json ← Windows/PowerShell variants
│   └── reference/                  ← 20 opt-in reference hooks
├── output-styles/
│   └── non-technical-user.md ← Plain-language output style
├── rules/                    ← 24 production rules + index
│   ├── 01-auto-checkpoint.md
│   ├── 02-scope-control.md
│   ├── ...
│   ├── 21-swift-standards.md
│   ├── 22-memory-discipline.md         ← NEW (memory tool patterns)
│   ├── 23-plugin-skill-discipline.md   ← NEW (skill vs command vs agent)
│   ├── 24-mcp-curation.md              ← NEW (MCP server selection)
│   └── security.md
├── scripts/                  ← Utility scripts
│   ├── statusline.sh             ← Statusline script (NEW)
│   ├── migrate-from-v0.4.sh      ← Migrate old install (NEW)
│   ├── validate-install.sh
│   ├── verify-local-sync.sh
│   └── ...
├── skills/                   ← 4 auto-triggered skills
│   ├── setup-project/
│   ├── pre-commit-review/
│   ├── mcp-setup/
│   └── memory-cleanup/
├── templates/                ← Reference templates
│   ├── CLAUDE.md.example
│   ├── settings.local.json.example
│   ├── mcp.json.example      ← NEW
│   └── statusline.example.sh ← NEW
├── install.sh                ← Classic installer (plugin-optional)
├── uninstall.sh
├── CHANGELOG.md
├── LICENSE                   ← MIT
├── README.md
└── SECURITY.md
```

---

## The 24 rules

Claude loads every file in `~/.claude/rules/` automatically at the start of each session.

### Safety & governance (1–7, 16)
| Rule | What it does |
|---|---|
| **01-auto-checkpoint** | git CHECKPOINT before risky changes; restore on "undo" |
| **02-scope-control** | 1-3 files free / 4-6 announce / 7-10 ask / 11+ refuse |
| **03-error-recovery** | Severity matrix, two-strike rule, cascading-failure prevention |
| **06-destructive-actions** | Hard-blocks `rm -rf`, `git push --force`, `DROP TABLE`, `.env` overwrites |
| **07-backup-strategy** | Timestamped `.backup-YYYYMMDD-HHMMSS` file-level backups |
| **16-production-standards** | Universal: immutability, file <800 lines, functions <50 lines |

### Communication & workflow (4, 5, 8, 9, 12, 17)
| Rule | What it does |
|---|---|
| **04-visual-verification** | Quick-scan UI verification |
| **05-session-management** | Start/end protocol; when to suggest `/clear` or `/compact` |
| **08-communication** | Jargon translation table; plain-language structure |
| **09-vague-prompt-handling** | Interpretation Ladder; "Just Do Something" rule |
| **12-memory** | Session handoff notes; ADRs under `docs/decisions/` |
| **17-development-workflow** | TDD Red→Green→Improve; Conventional Commits; branch strategy |

### Testing & quality (10, 11)
| Rule | What it does |
|---|---|
| **10-testing** | Automatic test triggers; unit/integration/e2e coverage; pre-commit hook |
| **11-ui-verification** | Playwright 7-step sequence at desktop/tablet/mobile; a11y; console errors |

### Language standards (13–15, 20, 21)
| Rule | What it does |
|---|---|
| **13-typescript-standards** | `Readonly<T>`, Zod, Vitest, no `any`, named props interfaces |
| **14-python-standards** | Pydantic at boundaries, `@dataclass(frozen=True)`, pytest 80%+ |
| **15-go-standards** | Accept interfaces / return structs, `-race`, errgroup |
| **20-rust-standards** | Rust 1.85 / Edition 2024, AFIT, `cargo deny`, `#![forbid(unsafe_code)]` |
| **21-swift-standards** | Swift 6.1 strict concurrency, `@Observable`, Swift Testing |

### Production playbook (18, 19, security)
| Rule | What it does |
|---|---|
| **18-observability** | OpenTelemetry, RED+USE methods, P0–P3 alerting, structured JSON logging |
| **19-api-versioning** | SemVer, URL path versioning, 4-signal deprecation, 90-day notice, 410 Gone |
| **security** | OWASP Top 10 + numerical thresholds, secrets, headers, rate limits |

### 2026 ecosystem (22, 23, 24) — NEW
| Rule | What it does |
|---|---|
| **22-memory-discipline** | When to use the Claude Code memory tool; one-fact-per-file pattern; `MEMORY.md` index |
| **23-plugin-skill-discipline** | When to make something a skill vs slash command vs subagent vs hook |
| **24-mcp-curation** | Which MCP servers are worth installing; how to scope them; auth patterns |

---

## Migrating from `claude-code-setup` v0.4.x

If you previously installed `tornikebolokadze1-cyber/claude-code-setup`:

```bash
# 1. Back up your current ~/.claude/ (just in case)
cp -r ~/.claude ~/.claude.backup-pre-v1

# 2. Run the migration script
git clone https://github.com/Jabanagithb/claude-code-project-setup.git
cd claude-code-project-setup
./scripts/migrate-from-v0.4.sh

# 3. Or do a clean install
./install.sh
```

The migration script:
- Renames `~/.claude/commands/setup-AI-Pulse-Georgia.md` → `~/.claude/commands/project-setup.md`
- Preserves any user-modified rule files (won't overwrite)
- Updates handoff notes referencing the old command name
- Reports drift between your local install and this repo

See [CHANGELOG.md](CHANGELOG.md) for the full v0.4 → v1.0 migration guide.

---

## Maintenance

After editing rules, templates, or scripts in your local `~/.claude/`, run:

```bash
~/.claude/scripts/verify-local-sync.sh
```

This performs a byte-level CRLF-normalized diff between your `~/.claude/` and this repo, and reports `MISSING_IN_REPO`, `MISSING_IN_LOCAL`, or `CONTENT_DIFFER`. Exits 0 when clean, 1 on drift. Use `--fix=push` for a dry-run of cp commands that would sync local changes back to the repo.

---

## Requirements

- [Claude Code](https://docs.claude.com/en/docs/claude-code) 2.0+ (May 2026 — supports plugins, skills, subagents, output styles, custom statuslines)
- Git
- For hooks: Node.js (Prettier, ESLint), Python (Black, Pylint), or Go (gofmt) depending on which languages you use
- For Playwright UI verification (rule 11): the `@modelcontextprotocol/server-playwright` MCP server (auto-suggested in `.mcp.json` template)

---

## Acknowledgments

This repo is a fork-and-modernize of [`tornikebolokadze1-cyber/claude-code-setup`](https://github.com/tornikebolokadze1-cyber/claude-code-setup) v0.4.1 (April 2026). That original earns credit for:

- The 22 base rules
- The Phase 0/1/2 audit flow + scaffolder delegation matrix
- The hook gallery, the `.gitleaks.toml` regex set, the `verify-local-sync.sh` drift detector
- The "adversarial-audit follow-up" culture (CHANGELOG admits "19 P0 + 24 P1 issues found by 5 review agents" before fixing in same-day v0.4.1)

This v1.0 adds the 2026 ecosystem layer (plugin, agents, skills, output style, statusline, MCP template, rules 22–24) and translates the user-facing prompts to English.

---

## License

MIT — see [LICENSE](LICENSE).
