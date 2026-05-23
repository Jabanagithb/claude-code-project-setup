# MCP Server Curation

MCP (Model Context Protocol) servers extend Claude Code with capabilities — browsing, GitHub, databases, error tracking, file access beyond the cwd. The temptation is to install everything. The reality is each MCP server is an attack surface, a context drain, and a maintenance commitment.

This rule is the curation guide.

---

## 1. The three scopes

| Scope | Lives at | Loaded when | Best for |
|---|---|---|---|
| **User** | `~/.claude.json` or `~/.claude/mcp/config.json` | Every session | Tools you use in many projects (GitHub, Playwright) |
| **Project** | `<project>/.mcp.json` | Only in that project | Project-specific DB, internal API, scoped Filesystem access |
| **Local** | Started ad hoc (stdio subprocess) | On-demand | One-off tools you're trying out |

**Precedence:** Managed > Project > User. A project-level GitHub config overrides the user-level one.

## 2. The shortlist (start here)

### Always worth it
- **Filesystem MCP** — read files outside the cwd (shared assets, monorepo packages). Set explicit paths; never grant `/` access.
- **Playwright MCP** — visual UI verification per rule 11. Critical for frontend projects.

### Worth it for most projects
- **GitHub MCP** — PR review, issue triage. Use a fine-grained PAT scoped to the repos you actually need.

### Worth it situationally
- **PostgreSQL / Supabase MCP** — schema introspection, query testing. **READ-ONLY** scope only. Never grant write.
- **Sentry MCP** — error context. Read-only. Useful when debugging production issues.

### Be skeptical of
- **Slack / Discord / Linear / Notion MCP** — only if the user has named those tools. Adds noise otherwise.
- **Brave Search / Google Search MCP** — duplicates `WebFetch`/`WebSearch`; usually not needed.
- **Filesystem MCP with `$HOME`** — too broad; scope it to the projects directory at most.

### Almost never worth it
- **Custom MCPs from <100-star repos** — security risk
- **"AI agent" wrapper MCPs** — usually re-implement built-in Agent tool
- **Any MCP requiring root / sudo** — red flag, audit before installing

## 3. Authentication patterns

| Auth method | When | Risk |
|---|---|---|
| **Env var token** | GitHub PAT, Anthropic key, Sentry auth | Token in env is acceptable; never write it into `.mcp.json` |
| **OAuth flow** | First-party servers (Linear, Notion official) | Fine, but watch redirect domains |
| **API key in config** | Quick local testing only | NEVER commit `.mcp.json` with a key — add to `.gitignore` first |
| **No auth (public)** | Filesystem (with local paths), Playwright | OK |

**Rule:** All credentials referenced from `.mcp.json` use the `${VAR_NAME}` syntax pointing to environment variables. The config file itself never contains a real secret.

## 4. The `additionalDirectories` permission

When you want Claude to read files outside the cwd, prefer:

```json
{
  "permissions": {
    "additionalDirectories": ["/Users/lasha/shared-libs", "/Users/lasha/design-tokens"]
  }
}
```

…over a Filesystem MCP with broad scope. `additionalDirectories` integrates with the same permission UX (Claude asks before reading), while a Filesystem MCP bypasses that.

## 5. Auditing before install

Before adding an MCP server to your config:

1. **Who maintains it?** Anthropic / Model Context Protocol org / well-known company → green. Anonymous one-person repo → red.
2. **What does it touch?** Read-only data access is fine. Anything that writes / sends emails / makes payments → audit the code.
3. **What auth scopes?** A GitHub MCP requesting `admin:repo` is suspicious. Read-only `repo`/`read:org` is reasonable.
4. **Transport?** stdio (local subprocess) is safer than HTTP/SSE (remote). For remote, verify TLS + cert pinning if available.
5. **Dependencies?** `npx -y @some-org/mcp-server` pulls fresh code every time. Pin a version when possible (`npx @some-org/mcp-server@1.2.3`).

## 6. Strict-mode for production

In CI or any restricted environment, run Claude Code with `--strict-mcp-config`:

```bash
claude --strict-mcp-config --mcp-config /etc/claude/locked.json
```

This ignores user-level and project-level configs and uses only the one passed in.

## 7. The `.mcp.json.example` baseline

This repo ships `~/.claude/templates/mcp.json.example` with five servers pre-configured:

| Server | Status | Why |
|---|---|---|
| Filesystem (`~/projects/`) | enabled by default | Common monorepo / shared-asset case |
| Playwright | enabled by default | Required for rule 11 visual checks |
| GitHub | enabled, requires `GITHUB_TOKEN` env var | PR review workflow |
| Sentry | commented out | Enable when working on production-tracked apps |
| PostgreSQL | commented out | Enable per-project, never user-scope |

Start from this template; remove what you don't need.

## 8. Common mistakes

❌ **Installing a Filesystem MCP with `/` scope** — give it minimum paths.

❌ **Writing API keys into committed `.mcp.json`** — use `${ENV_VAR}` always.

❌ **Adding 12 MCPs because they look cool** — each one eats context window and adds attack surface.

❌ **PostgreSQL MCP with write permissions** — never. Use read-only role.

❌ **Forgetting to add `.mcp.json` to `.gitignore`** if it contains anything user-specific. (For pure env-var refs, commit it.)

❌ **GitHub MCP with admin scope** for a simple PR review use case.

## 9. Skill that helps

The `mcp-setup` skill (in `~/.claude/skills/mcp-setup/`) auto-triggers when a project has no `.mcp.json` but needs one. It uses this rule's guidance to propose the right set.
