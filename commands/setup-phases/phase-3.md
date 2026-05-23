## Phase 3: Post-Setup Polish (Optional Enhancements)

Phase 0 detected the project. Phase 1 built the infrastructure. Phase 2 generated working code with the first commit. Now Phase 3 offers optional polish that turns a good setup into a great one.

**Every step in this phase is opt-in.** Don't push. Offer, then move on if the user declines.

---

### 3.0 — Decide whether to run Phase 3

After Phase 2's success summary, ask:

```
🎁 Your project is set up and working. I can also do these optional things:

  1. Pick a Claude Code statusline (shows model, branch, context %, cost at the bottom)
  2. Wire up MCP servers (GitHub, Playwright, Filesystem) — for richer Claude integrations
  3. Enable opt-in reference hooks (TDD gate, plan gate, secret scanner)
  4. Install project-scoped subagents (security-auditor, code-reviewer)
  5. Write the first ADR (Architecture Decision Record) for the stack choice
  6. Skip all of this — I'm done

Pick any (e.g. "1 and 4") or "skip".
```

If user picks "skip" or "done": print a one-line wrap-up and exit. Don't loop.

If user picks ≥1: run those sub-steps in order; ask once after each whether to continue.

---

### 3.1 — Activate the statusline

If `~/.claude/scripts/statusline.sh` exists (it does, after install), offer to wire it up:

```
The statusline shows model, context %, current branch, PR state, session cost at
the bottom of your Claude Code window. Want me to enable it?
```

If yes: edit `~/.claude/settings.json` to add:

```json
{
  "statusLine": {
    "type": "command",
    "command": "~/.claude/scripts/statusline.sh",
    "padding": 2,
    "refreshInterval": 5
  }
}
```

(Use `jq` to merge into existing settings; back up first to `~/.claude/settings.json.backup-{timestamp}`.)

If no: skip silently.

---

### 3.2 — Wire up MCP servers

Read the curated template `~/.claude/templates/mcp.json.example`. Compare against the project's tech stack:

- Frontend (React/Vue/Svelte detected) → suggest **Playwright** MCP
- GitHub repo (`.git/config` mentions github.com) → suggest **GitHub** MCP
- Monorepo / shared assets directory referenced → suggest **Filesystem** MCP with that path
- Supabase / PostgreSQL detected → suggest **PostgreSQL** MCP **read-only**

Ask:

```
Based on this stack, I'd suggest these MCP servers:
  ✓ Playwright   — for rule 11 visual UI checks
  ✓ GitHub       — for PR review (needs GITHUB_TOKEN env var)
  ✓ Filesystem   — for cross-folder reads (path: /Users/<you>/projects)

Want me to write .mcp.json with these? [yes / pick subset / skip]
```

If yes: write `.mcp.json` at project root using the template, filtered to the chosen servers. Tell the user which env vars to set. If `.mcp.json` already exists: backup as `.mcp.json.backup-{timestamp}` first, then write.

If `GITHUB_TOKEN` isn't already set: tell the user how to create one (https://github.com/settings/personal-access-tokens/new), what scopes to grant (fine-grained: `repo`, `read:org`, optionally `workflow`), and where to add it (their shell rc, not the `.mcp.json`).

---

### 3.3 — Enable optional reference hooks

The 20 hooks in `~/.claude/hooks/reference/` are opt-in. Based on the project type, suggest:

- **All projects**: `secret-scanner`, `conventional-commits`
- **JS/TS or Python projects**: `tdd-gate` (block edits without a corresponding test file)
- **Larger projects (>20 files)**: `plan-gate` (warn when no `.spec.md` exists for the change)
- **Open source projects**: `console-log-cleaner`
- **Teams**: `telegram-notifications` or `desktop-notification-on-stop`

Ask:

```
Optional hooks I'd recommend for this project:
  ✓ secret-scanner          — scans for 30+ provider API keys before commit
  ✓ conventional-commits     — enforces feat:/fix:/docs:/... commit message prefix
  ✓ tdd-gate                — blocks edits to source files that have no matching test file
  ✓ console-log-cleaner      — warns about console.log in production branches

Pick which to enable or 'skip'.
```

For each picked hook: merge its `hooks` block from `~/.claude/hooks/reference/<name>.json` into `~/.claude/settings.json` via `jq -s '.[0] * .[1]'`.

---

### 3.4 — Install project-scoped subagents

The 5 user-level agents (`~/.claude/agents/`) are auto-available everywhere. For project-specific agents, install at `.claude/agents/`. Suggest:

```
Want a project-scoped subagent for your stack?
  ✓ security-auditor (user-level — already available, no install needed)
  ✓ code-reviewer    (user-level — already available)
  ✓ test-writer      (user-level — already available)

Project-specific suggestions:
  ✓ {if Next.js detected}: nextjs-perf-auditor.md
  ✓ {if FastAPI detected}: fastapi-route-reviewer.md
  ✓ {if Supabase detected}: supabase-rls-auditor.md
```

If the user wants any project-specific agent: create the file under `.claude/agents/<name>.md` with a stack-tailored body. Otherwise skip.

---

### 3.5 — Write the first ADR

Even if it's just "we picked Next.js + Supabase because…", an Architectural Decision Record is a great first entry in `docs/decisions/`. Phase 1 created `docs/decisions/001-initial-setup.md` as a placeholder; flesh it out now.

Ask:

```
Want me to write an ADR explaining why this stack was chosen?

It would document:
  - The decision (e.g., Next.js 15 + Supabase + Vercel)
  - The reasoning (from Phase 2's choices)
  - Alternatives considered
  - Consequences / trade-offs

Useful for: onboarding new developers, future-you forgetting why this was picked.
```

If yes: write `docs/decisions/001-initial-stack-choice.md` using the standard ADR template (Title / Date / Status / Context / Decision / Reasoning / Consequences). Reference the Phase 2 selections.

---

### 3.6 — Optional: enable the `non-technical-user` output style

If during Phase 2 the user described non-technical preferences (e.g., wanted screenshots, plain language explanations, asked you to translate jargon), offer:

```
I noticed you prefer plain-language explanations + screenshots. There's a
built-in output style for that called 'non-technical-user'. It applies to
every Claude Code session (not just /project-setup).

Want me to set it as your default?
```

If yes: edit `~/.claude/settings.json` to set `"outputStyle": "non-technical-user"`.

---

### 3.7 — Wrap-up

After all chosen sub-steps:

```
🎉 Polish complete. Here's what changed:
  ✓ Statusline enabled — see the bottom bar
  ✓ MCP servers wired (Playwright, GitHub) — set GITHUB_TOKEN before using
  ✓ Hooks enabled: secret-scanner, conventional-commits
  ✓ ADR written at docs/decisions/001-initial-stack-choice.md
  ✓ Output style set to non-technical-user

Your project is ready. Start describing what you want to build next.
```

Commit a final CHECKPOINT for Phase 3:

```bash
git add -A && git commit -m "$(cat <<'EOF'
CHECKPOINT: Phase 3 polish complete

What was done: Activated statusline, wired MCP servers, enabled reference hooks,
wrote first ADR, set output style.

Files changed: settings.json, .mcp.json, docs/decisions/001-initial-stack-choice.md
Status: WORKING

Co-Authored-By: Claude Opus 4.7 (1M context) <noreply@anthropic.com>
EOF
)"
```

---

### Rules for the model running Phase 3

- **One offer per sub-step.** If the user declines a sub-step, don't re-ask in a different wording.
- **No silent changes.** Every edit to `settings.json` or `.mcp.json` is backed up first AND announced.
- **Skip is always valid.** "Just done" or "skip" at any point exits cleanly.
- **Respect existing config.** If the user already has a statusline / MCP / output style, don't overwrite — offer to merge, or skip.
- **Don't oversell.** These are nice-to-have. The project already works after Phase 2.
