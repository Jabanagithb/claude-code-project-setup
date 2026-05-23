---
description: Runs a quick self-review of staged changes before any `git commit` invocation. Catches obvious issues (secrets, console.log, TODO without owner, missing tests for new functions) before they enter history. Triggered automatically when Claude is about to run `git commit`.
disable-model-invocation: false
allowed-tools: Bash, Read, Grep
---

# Pre-Commit Review Skill

Run a 60-second sanity sweep on staged changes before any `git commit` runs. This is a guard, not a blocker — it surfaces issues for the user to decide on.

## When to trigger

Before any `git commit` command. Specifically:
- `git commit -m "..."`
- `git commit`
- `git commit -a`
- NOT before `git commit --amend` if no new staged changes (allow rapid amend cycles)

## What to check

Run these in parallel via Bash, on `git diff --cached`:

### 1. Hardcoded secrets
```bash
git diff --cached | grep -iE 'password\s*=\s*["'"'"'][^"'"'"']{4,}|api[_-]?key\s*=\s*["'"'"'][^"'"'"']{4,}|secret\s*=\s*["'"'"'][^"'"'"']{4,}|sk-ant-[a-zA-Z0-9-]{20,}|sk-proj-[a-zA-Z0-9]{20,}|AKIA[0-9A-Z]{16}'
```
If any hit: **BLOCK with strong recommendation**. Suggest `git restore --staged <file>` + move secret to env var.

### 2. Debug statements in production paths
```bash
git diff --cached -- '*.ts' '*.tsx' '*.js' '*.jsx' | grep -E '^\+.*console\.(log|debug|warn)' | grep -v -E 'test|spec|__tests__|scripts/'
```
If hit: warn, don't block.

```bash
git diff --cached -- '*.py' | grep -E '^\+.*\b(print|pprint)\(' | grep -v -E 'test|tests'
```
Same.

### 3. Unowned TODOs
```bash
git diff --cached | grep -E '^\+.*\b(TODO|FIXME|XXX|HACK)\b' | grep -v -E 'TODO\(.+\)|FIXME\(.+\)'
```
A bare `TODO:` without an owner like `TODO(lasha):` is hard to track down later. Warn.

### 4. New functions without tests
For each new function in the diff (heuristic: lines matching `^\+(function|def|fn|func)`), check whether a test file mentions its name. If not, warn:
> `{function_name}` was added but no test file mentions it.

### 5. Files >800 lines
```bash
for f in $(git diff --cached --name-only); do
  lines=$(wc -l < "$f" 2>/dev/null || echo 0)
  [ "$lines" -gt 800 ] && echo "$f: $lines lines (exceeds 800 max per rule 16)"
done
```

### 6. Commit message lint (if message provided)
Match `~/.claude/rules/17-development-workflow.md` Conventional Commits format:
- Starts with `feat:`, `fix:`, `docs:`, `refactor:`, `test:`, `chore:`, `perf:`, `ci:` (or `CHECKPOINT:` for auto-checkpoints)
- Subject line ≤72 characters
- Not "wip", "stuff", "update", "fix" alone

## Output

```
🧐 Pre-commit review — {N files, +M -L lines staged}

🔴 BLOCKING:
  - {hardcoded secret in path:line}

🟡 WARN:
  - {console.log in src/foo.ts:42}
  - {bare TODO in src/bar.ts:88}
  - {function `processOrder` added in src/orders.ts:120 has no test file referencing it}

✅ Looks clean:
  - {commit message follows Conventional Commits}
  - {no large files added}

Proceed with commit? [yes / abort and let me fix]
```

If BLOCKING is empty and there are only nits, commit immediately. If BLOCKING is non-empty, abort the commit and tell the user what to fix.

## Hard rules

- Never `git restore --staged` automatically. Surface the issue; let the user decide.
- Never modify the commit message. Surface its problems.
- If the user says "commit anyway" after a blocking finding, log the override to `~/.claude/audit-logs/precommit-overrides-YYYY-MM-DD.log` and proceed.

## When NOT to trigger

- Inside `.git/hooks/` or `pre-commit` framework hooks (those already cover this)
- On `git commit --no-verify` (the user is explicitly opting out)
- On `git revert`, `git merge --abort`, `git rebase --continue` (different intent)
