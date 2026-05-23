# Plugin & Skill Discipline (when to use what)

Claude Code in May 2026 offers five orthogonal extension mechanisms. Picking the wrong one causes friction. This rule is the decision tree.

---

## The five mechanisms

| Mechanism | Lives at | Triggered by | Best for |
|---|---|---|---|
| **Rule** | `~/.claude/rules/NN-name.md` | Auto-loaded every session | Persistent behavior change (e.g., "always use parameterized queries") |
| **Slash command** | `~/.claude/commands/<name>.md` | User types `/<name>` | A one-shot named workflow the user invokes |
| **Skill** | `~/.claude/skills/<name>/SKILL.md` | Auto-detected context match | A workflow Claude should offer when it spots the right moment |
| **Subagent** | `~/.claude/agents/<name>.md` | Auto-delegated or explicit | Isolated work with its own context, tool restrictions, model |
| **Hook** | Entry in `settings.json` → `hooks` | Tool lifecycle events | Deterministic enforcement (block, log, transform) |
| **Output style** | `~/.claude/output-styles/<name>.md` | User picks one | Replaces or layers on the system prompt — changes how Claude talks |

---

## Decision tree

```
Need to add behavior?
├── Is it a hard rule that should ALWAYS apply?
│   └── YES → Rule (or hook if it can be enforced deterministically)
│
├── Should the user invoke it explicitly with a name?
│   ├── YES → Slash command
│   └── NO (Claude should offer it when relevant) → Skill
│
├── Does it need its own context window / model / tool set?
│   └── YES → Subagent
│
├── Should it block/transform/log a specific tool call?
│   └── YES → Hook
│
└── Does it change Claude's tone, role, or output format wholesale?
    └── YES → Output style
```

## Concrete examples

### Use a **rule** when:
- "Always check OWASP before deploying" → `security.md`
- "Never delete files without asking" → `06-destructive-actions.md`
- "Functions must be <50 lines" → `16-production-standards.md`

Rules are passive — they shape every response.

### Use a **slash command** when:
- "I want a command called `/project-setup` that bootstraps a project" → `commands/project-setup.md`
- "I want `/deploy` to package and push" → `commands/deploy.md`

Slash commands are explicit user actions with names worth remembering.

### Use a **skill** when:
- "When I open Claude in an empty directory, suggest `/project-setup`" → `skills/setup-project/SKILL.md`
- "Before any `git commit`, do a quick self-review" → `skills/pre-commit-review/SKILL.md`
- "When I'm working on a frontend with no MCP servers configured, recommend Playwright MCP" → `skills/mcp-setup/SKILL.md`

Skills are Claude's "I noticed..." offers. They auto-trigger on detected context.

### Use a **subagent** when:
- "Run a security audit but isolate its tool set to read-only and use Opus" → `agents/security-auditor.md`
- "Have a code reviewer that can't write code, only read and analyze" → `agents/code-reviewer.md`

Subagents work in their own context window. Use them when:
- The task needs many tool calls and would bloat the main context
- The task needs a different tool allowlist (e.g., read-only for safety)
- The task needs a different model (Opus for deep analysis, Haiku for quick lookups)

### Use a **hook** when:
- "Block any attempt to run `rm -rf /`" → `PreToolUse` hook matching `Bash`
- "Auto-format every TypeScript file Claude writes" → `PostToolUse` hook matching `Write|Edit`
- "Log every Bash command to an audit file" → `PreToolUse` hook matching `Bash`

Hooks are deterministic enforcement — they run regardless of what Claude "feels like".

### Use an **output style** when:
- "Talk to me in plain language; no jargon" → `output-styles/non-technical-user.md`
- "Always lead with a Mermaid diagram before explaining" → `output-styles/diagrams-first.md`
- "Leave `TODO(human)` markers for me to fill in" → `output-styles/learning-mode.md`

Output styles replace or layer onto the system prompt. They change *who Claude is* in this session.

## Common mistakes

| Mistake | Why it's wrong | What to use instead |
|---|---|---|
| Putting "the user is non-technical" in a rule | Rules are universal; not every session is with this user | Output style + project-level setting |
| Making the security audit a slash command | The user shouldn't have to remember to invoke it | Hook (PreToolUse on Bash) + subagent for deep audits |
| Making "format on save" a skill | Should fire 100% of the time, deterministic | Hook (PostToolUse on Edit) |
| Making "run tests after every change" a rule | Rules are policy, not action | Hook (PostToolUse) + rule that says "tests must pass" |
| Building a subagent for a one-time question | Subagents are for tasks done many times | Just do it directly |

## Anti-patterns

❌ **Rule sprawl.** If your rules folder has >30 files, you're using rules for things that should be hooks (deterministic) or skills (contextual). Consolidate.

❌ **Skill that always fires.** If a "skill" runs in every session, it's not contextual — make it a rule.

❌ **Subagent that's actually a tool call.** If the subagent does one thing and returns, just call the tool directly.

❌ **Hook that asks the user.** Hooks are deterministic; for "ask the user", use a slash command or skill.

❌ **Output style that enforces security.** Output styles change tone, not policy. Security stays in rules + hooks.

## When in doubt

Start with the lightest-weight mechanism that works:

1. Try a rule first (passive guidance)
2. If you need a named invocation → slash command
3. If you need auto-triggering → skill
4. If you need isolation or different tools/model → subagent
5. If you need deterministic enforcement → hook
6. If you need persona-level change → output style

You can always upgrade. Downgrading (subagent → rule) is harder because tool calls accumulate.
