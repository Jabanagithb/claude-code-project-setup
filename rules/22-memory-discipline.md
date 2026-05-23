# Memory Discipline (Claude Code memory tool)

Claude Code maintains a per-project persistent memory at:

```
~/.claude/projects/<sha1(cwd)>/memory/
├── MEMORY.md              ← Index loaded into context every session
├── <topic-slug>.md         ← One file per fact
└── ...
```

This file is for guiding what goes there, what doesn't, and when to clean up.

---

## 1. The format

Each memory file is one fact with frontmatter:

```markdown
---
name: nextjs-app-router-redirect
description: How redirect() works in Next.js App Router server components
metadata:
  type: feedback | project | reference | user
---

In Next.js App Router server components, `redirect('/login')` throws an error
internally — wrap it in try/catch ONLY if you intentionally want to catch the
throw. Otherwise let it bubble.

**Why:** Common confusion when migrating from Pages Router where redirect was sync.
**How to apply:** When debugging "redirect not working" in server components,
check the surrounding try/catch first.
```

`MEMORY.md` is the index — one line per memory:

```markdown
- [Next.js redirect()](nextjs-app-router-redirect.md) — Server-component throw-based redirect
- [Supabase RLS pattern](supabase-rls-tenant-scoping.md) — RLS for multi-tenant tables
- [Docker compose .env loading](docker-compose-env-precedence.md) — .env vs --env-file precedence
```

## 2. The four memory types

| Type | When to use | Lifespan |
|---|---|---|
| **user** | Who the user is — role, expertise level, persistent preferences | Forever |
| **feedback** | Guidance the user has given on how Claude should work; corrections; confirmed approaches | Forever, until contradicted |
| **project** | Ongoing work, goals, or constraints not derivable from code/git history | Until the project ends |
| **reference** | Pointers to external resources (URLs, dashboards, tickets) | Until URL dies |

## 3. What to save

✅ **Save these:**
- A debugging insight that wasn't obvious (took >15 min to figure out)
- A user preference that changes how to work (e.g., "user prefers tabs over spaces")
- A non-obvious project constraint (e.g., "this DB cluster only allows 20 concurrent connections")
- A reference URL the user uses frequently (their Sentry dashboard, their internal wiki)
- The user's role / experience level (informs how to explain things)

❌ **Don't save these:**
- Anything visible in the code (e.g., "the App component is in src/App.tsx")
- Anything in git history (e.g., "we added X feature in commit abc1234")
- Anything in CLAUDE.md (it's already loaded every session)
- Conversation-specific context (it'll be irrelevant in the next session)
- Code samples (memory is for facts, not code)
- Anything secret (passwords, tokens, PII — those go in env vars)

**If asked to remember something you shouldn't save:** ask what was non-obvious about it. Save that instead.

## 4. The MEMORY.md hygiene loop

After ANY meaningful work session, the agent should consider:

1. **Did I learn something the next session would need?** → write a memory
2. **Did I rely on a memory that proved wrong / out of date?** → fix or delete it
3. **Is MEMORY.md getting cluttered (>50 entries)?** → suggest running the `memory-cleanup` skill

## 5. Linking discipline

In the body of a memory file, link to related memories with `[[other-slug]]`:

```markdown
This pattern complements [[supabase-rls-tenant-scoping]] when multi-tenancy
needs row-level isolation.
```

A `[[name]]` to a non-existent memory is OK — it marks something worth writing
later, not an error.

## 6. Verification before recommending

When a memory file says "the project uses X" or "function Y exists at Z":
- **Verify it's still true** before acting on it: read the named file, grep for the name
- If contradicted, **update or delete** the memory before continuing
- Memory snapshots a moment in time; code changes; trust but verify

## 7. What to do if memory is missing

If you find yourself solving the same problem the second time, the memory loop failed:

1. Solve the problem
2. Write the memory describing the solution + the trigger
3. Add it to MEMORY.md
4. Next time, the index will help you find it

## 8. The 200-entry threshold

When the memory directory exceeds 200 files, the `memory-cleanup` skill triggers automatically. Don't let it grow indefinitely — stale memories are worse than missing memories because they actively mislead.

---

## See also

- `~/.claude/rules/12-memory.md` — session handoff notes (different mechanism, complementary)
- `~/.claude/skills/memory-cleanup/SKILL.md` — automated cleanup
- `~/.claude/rules/23-plugin-skill-discipline.md` — when to use a skill vs a rule vs a memory
