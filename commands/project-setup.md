---
description: Bootstrap any new or existing project with production infrastructure — rules, security, testing, CI, hooks, agents, MCP servers
allowed-tools: Read, Write, Edit, Bash, Glob, Grep, Agent, TodoWrite, WebFetch, WebSearch
argument-hint: "[project-name]"
arguments:
  - name: project_name
    description: Optional project name. If omitted, derives from current directory.
model: opus
effort: high
---

# /project-setup

You are bootstrapping a complete software project with production-grade infrastructure. This command runs in **two modes**, auto-detected:

1. **NEW_PROJECT** — current directory is empty or has only trivial config files. Full greenfield setup.
2. **EXISTING_PROJECT** — current directory already has code. Audit, fill gaps, merge non-destructively.

The user is non-technical. Communicate in plain language. Use checkpoints. Never delete without asking.

# How to run

Execute the phase files **in this exact order** by reading and following each one. Each phase sets variables the next phase consumes (`PROJECT_MODE`, `DETECTED_STACK`, `AUDIT_RESULTS`, `PHASE1_CHANGES`).

## Phase 0 — Project Analysis

Read and follow `~/.claude/commands/setup-phases/phase-0.md` (or `.claude/commands/setup-phases/phase-0.md` if installed at project scope).

This phase detects whether this is a new or existing project, runs a 7-category audit of `.claude/`, `.github/`, root config, project structure, IDE config, and tech-stack signals, then asks the user to confirm before continuing.

## Phase 1 — Infrastructure Setup

Read and follow `~/.claude/commands/setup-phases/phase-1.md`.

Creates the universal infrastructure every project needs regardless of tech stack: `CLAUDE.md`, `.claude/` with rules and settings, `.github/` workflows + dependabot + templates, `.vscode/`, `src/` + `tests/`, `docs/`, root config files, IDE settings, MCP config placeholder, handoff template. Twelve sub-steps. For existing projects, uses per-file merge strategies (`SKIP_IF_EXISTS`, `MERGE_APPEND`, `DEEP_MERGE`, `BACKUP_AND_RECREATE`) so nothing valuable is overwritten.

## Phase 2 — Idea & Tech Stack

Read and follow `~/.claude/commands/setup-phases/phase-2.md`.

Conversational. Asks the user what they want to build, detects signals from the description, asks up to 3 clarifying questions, then either auto-selects a stack from the matrix or lets the user choose manually. Confirms before generating code. Delegates to community scaffolders (`npx create-next-app@latest`, `cookiecutter`, `npm create vite@latest`, `npm create cloudflare@latest`) and layers Claude Code conventions on top. For niche stacks without mature scaffolders (AI agent, Telegram bot, n8n workflow, hybrid code+n8n), copies from `~/.claude/archive/bootstrap-templates/`.

## Phase 3 — Post-Setup Polish

Read and follow `~/.claude/commands/setup-phases/phase-3.md`.

After the project is bootstrapped and the first commit exists, this phase offers post-setup enhancements: pick a Claude Code statusline, wire up suggested MCP servers (Playwright, GitHub, Filesystem), enable optional reference hooks (TDD gate, plan gate, secret scanner), install pre-configured subagents into the project scope, and write the first ADR. Each step is opt-in.

# Notes for the model

- **Argument handling.** `$1` (project_name) is optional. If omitted and `PROJECT_MODE = NEW_PROJECT`, ask the user for a project name in Phase 1 (sub-step 1.1). For `EXISTING_PROJECT`, default to the current directory's basename.
- **English-only.** Communicate in clear English. Avoid jargon. Use the rules in `~/.claude/rules/08-communication.md` for tone.
- **No surprises.** Before any multi-file change, summarize what's about to happen and ask for confirmation. The `02-scope-control.md` thresholds apply (1-3 free, 4-6 announce, 7-10 ask, 11+ refuse without explicit confirmation).
- **Checkpoint discipline.** Auto-commit a `CHECKPOINT: ...` after Phase 1, after Phase 2, and after Phase 3 (per `01-auto-checkpoint.md`).
- **Verify visually when possible.** If a UI was generated, take a Playwright screenshot at desktop + mobile + tablet viewports (per `11-ui-verification.md`) and show the user before declaring success.

# Backward compatibility

A thin alias `commands/setup.md` may exist for muscle memory. It redirects here. The legacy `commands/setup-AI-Pulse-Georgia.md` from versions ≤ 0.4.x is **not** included in v1.0+; the migration script `scripts/migrate-from-v0.4.sh` preserves any user-modified rules and rewrites old command paths in handoff notes.
