---
description: Suggests installing curated MCP servers when the project uses external APIs but has no .mcp.json (or has an empty one). Recommends Playwright when rule 11 UI checks would be useful, GitHub when working on a public repo, Filesystem when crossing directory boundaries, etc.
disable-model-invocation: false
allowed-tools: Bash, Read, Write
---

# MCP Setup Skill

Suggest relevant MCP servers based on what the project does. Reference `~/.claude/rules/24-mcp-curation.md` for the full curation guide.

## When to trigger

ANY of:
- Project has NO `.mcp.json` file
- Project has `.mcp.json` but `mcpServers` is empty `{}`
- Project uses Playwright in rule 11 verifications but no Playwright MCP server is configured
- Project is a GitHub repo (`.git/config` references github.com) but no GitHub MCP server
- Project has frontend code (JSX/TSX/Vue/Svelte files) but no Playwright MCP for visual checks

Check via:
```bash
if [ ! -f .mcp.json ] || ! jq -e '.mcpServers | length > 0' .mcp.json >/dev/null 2>&1; then
  HAS_MCP=false
else
  HAS_MCP=true
fi
```

## Recommendation logic

Based on detected project type:

### Universal (suggest for nearly every project)
- **Filesystem MCP** (`@modelcontextprotocol/server-filesystem`) — if the project references files outside the cwd (e.g., shared assets directory, monorepo packages, design-system imports)

### Web / frontend projects
- **Playwright MCP** (`@modelcontextprotocol/server-playwright` or `@playwright/mcp`) — visual checks per rule 11, screenshot diffs, browser automation
- **GitHub MCP** (`@modelcontextprotocol/server-github`) — PR review, issue triage, gh-actions integration

### Backend / API projects
- **PostgreSQL MCP** (`@modelcontextprotocol/server-postgres`) — read-only schema introspection + query testing (DO NOT enable write access automatically)
- **GitHub MCP** — same as above

### Data / analytics projects
- **Filesystem MCP** with the data directory whitelisted
- **PostgreSQL MCP** or warehouse-specific MCP

### Don't recommend
- Slack/Discord/Linear/Notion MCPs unless the user has mentioned using those tools
- Anything that requires an API key the user clearly doesn't have

## Behavior

Compose this message and offer:

> 💡 I noticed this project doesn't have any MCP servers configured.
> Based on what I see (`{detected: web frontend, GitHub repo, no DB}`), I'd suggest:
>
> - **Playwright** — for the visual UI checks in rule 11
> - **GitHub** — for PR review, issues
> - **Filesystem** — if you reference files outside this folder
>
> I can write a starter `.mcp.json` based on `~/.claude/templates/mcp.json.example`. You'd just need to fill in the GitHub PAT.
>
> Want me to do that? [yes / pick from full list / skip]

If user says yes:
1. Read `~/.claude/templates/mcp.json.example`
2. Filter to the recommended servers
3. Write to `./.mcp.json` (project root)
4. Tell the user which environment variables / tokens they need to set
5. Add `.mcp.json` to `.gitignore` if it contains tokens (it shouldn't — tokens should be env vars)

If "pick from full list": show the full menu from rule 24.

If "skip": create `.claude/.skip-mcp-suggest` marker so this skill doesn't fire again.

## Hard rules

- Never auto-install an MCP server that requires a credential without asking for the credential first
- Never write a credential directly into `.mcp.json` — always use env var references (`${GITHUB_TOKEN}`)
- Never enable a write-capable MCP (PostgreSQL with write permission, GitHub with write permission) without explicit user opt-in
- Never recommend an MCP that hasn't been published to the official registry or maintained by Anthropic / well-known maintainers

## When NOT to trigger

- Project already has `.mcp.json` with ≥1 server
- The marker file `.claude/.skip-mcp-suggest` exists
- The user has explicitly disabled MCP via `--strict-mcp-config`
