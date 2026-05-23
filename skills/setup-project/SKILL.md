---
description: Suggests running /project-setup when the user opens Claude Code in a directory that lacks both .claude/ and CLAUDE.md. Use when the cwd has no Claude configuration but has either source files (existing project) or is empty (new project).
disable-model-invocation: false
allowed-tools: Bash, Read
---

# Setup Project Skill

This skill triggers automatically when Claude Code starts a session in a directory that is missing Claude configuration. It offers to run `/project-setup`.

## Detection

The skill fires when ALL of these are true:
- Current directory has NO `CLAUDE.md` file
- Current directory has NO `.claude/` directory
- Current directory is either:
  - Empty (or has only `.gitignore`, `LICENSE`, `README.md`) → NEW project, or
  - Has source files (`package.json`, `pyproject.toml`, `go.mod`, `Cargo.toml`, `src/`, etc.) → EXISTING project

Check via:
```bash
[ ! -f CLAUDE.md ] && [ ! -d .claude ] && {
  if [ -z "$(ls -A . 2>/dev/null | grep -v -E '^\.git$|^README\.md$|^LICENSE$|^\.gitignore$')" ]; then
    echo "NEW_PROJECT"
  elif [ -f package.json ] || [ -f pyproject.toml ] || [ -f go.mod ] || [ -f Cargo.toml ] || [ -d src ]; then
    echo "EXISTING_PROJECT"
  fi
}
```

## Behavior

If detected, say to the user (once per session, then leave them alone):

> 💡 This project has no Claude Code configuration yet.
> Run `/project-setup` to scaffold:
> - 24 production rules (security, testing, communication, code standards)
> - Pre-configured GitHub workflows, dependabot, issue/PR templates
> - 5 subagents (security audit, code review, test writer, DB architect, dep auditor)
> - 4 auto-triggered skills
> - Custom statusline + curated MCP server template
>
> The command auto-detects whether this is a new or existing project and is non-destructive on existing code.
>
> Want me to run it now?

## Do NOT trigger if

- A `CLAUDE.md` already exists (project is set up — leave it alone)
- A `.claude/` directory exists, even empty (user has started configuration)
- The directory contains only `.git/` and nothing else (probably an empty clone, will be populated)
- The user has explicitly said "don't suggest setup" or `/project-setup --skip-suggest` was run

## Notes

This skill is a one-shot suggestion. It does not block, does not repeat across sessions in the same project, and is silently overridable by creating an empty `.claude/.skip-setup-suggest` marker file.
