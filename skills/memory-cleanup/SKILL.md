---
description: Reviews Claude Code's auto-built memory at ~/.claude/projects/<hash>/memory/ when it exceeds 200 entries or hasn't been reviewed in 90 days. Removes stale entries, merges duplicates, prunes the MEMORY.md index. Per rule 22-memory-discipline.
disable-model-invocation: false
allowed-tools: Read, Bash, Edit, Write
---

# Memory Cleanup Skill

Claude Code builds a per-project memory at `~/.claude/projects/<project-hash>/memory/`. Over time it accumulates noise: duplicate facts, entries that are no longer true, references to deleted files. This skill cleans it up.

## When to trigger

ANY of:
- Total memory file count exceeds **200**
- `MEMORY.md` index size exceeds **5,000 lines**
- Oldest memory file is >**180 days old** AND has never been read in a session
- User says "memory is getting bloated" or similar
- User runs `/memory --cleanup` (when that command exists)

Check via:
```bash
HASH=$(echo -n "$(pwd)" | md5sum | awk '{print $1}')
MEM_DIR="$HOME/.claude/projects/$HASH/memory"
COUNT=$(find "$MEM_DIR" -type f -name '*.md' 2>/dev/null | wc -l)
[ "$COUNT" -gt 200 ] && echo "TRIGGER"
```

## Cleanup workflow

### 1. Inventory
List every memory file with frontmatter type + date + size. Build a table:

```
| filename                 | type     | size | created   | refs in MEMORY.md |
|--------------------------|----------|------|-----------|-------------------|
| nextjs-routing-fix.md    | feedback | 312B | 2025-11-02| ✓                 |
| stripe-webhook-secret.md | project  | 180B | 2026-01-15| ✓                 |
| ...                      |          |      |           |                   |
```

### 2. Categorize each file
For each memory, decide:
- **KEEP** — still true, still useful, recent enough
- **MERGE** — duplicates another memory; combine them
- **UPDATE** — fact has changed but topic still useful
- **DELETE** — stale (refers to deleted code, fixed bug, decision reversed)

Decision rules:
- `type: feedback` older than 1 year and the named file no longer exists → DELETE
- `type: project` referencing a phase/feature that has shipped → consider DELETE (it's in git history now)
- `type: user` — KEEP unless contradicted by newer memory
- `type: reference` — verify the URL/dashboard still exists; if not, DELETE

### 3. Verify each named entity
Before deleting a memory that references a file, function, or flag, run:
```bash
grep -r "{entity_name}" --include='*' 2>/dev/null | head -3
```
If it still exists, recategorize from DELETE to UPDATE.

### 4. Show the user the plan

```
🧠 Memory cleanup proposal

Total memories: {N}
Proposed actions:
  ✅ Keep: {K}
  🔀 Merge: {M} pairs → {M/2} entries
  ✏️ Update: {U}
  🗑️ Delete: {D}

📋 Detail (first 10 of each):

🔀 Merges:
  - nextjs-routing-fix.md + app-router-redirect-pattern.md → nextjs-routing.md
  - [...]

🗑️ Deletes (with reason):
  - old-vercel-deploy-step.md — references `next.config.js` which no longer exists
  - stripe-webhook-fix.md — bug was fixed in commit abc1234 (3 months ago)
  - [...]

✏️ Updates:
  - supabase-pgvector-pattern.md — references Supabase API v1; now v2
  - [...]

Proceed? [yes / show full plan / skip specific items / cancel]
```

### 5. Execute (after user confirms)

For each action:
- **DELETE**: `rm <file>`, then `sed -i '/<filename>/d' MEMORY.md`
- **MERGE**: combine bodies, deduplicate, keep the most recent file's frontmatter, update `MEMORY.md` to point to the new combined file
- **UPDATE**: Edit the file, refresh the body, optionally bump a `last_verified` frontmatter field

### 6. Final report

```
✅ Memory cleanup complete

Before: {N} files, {bytes} total
After:  {M} files, {bytes} total ({delta} freed)

Actions taken:
  Deleted: {D}
  Merged: {M}
  Updated: {U}

Backup saved: ~/.claude/memory-backup-{timestamp}/

MEMORY.md index refreshed.
```

## Hard rules

- **Always back up** the memory directory before any deletions: `cp -r ~/.claude/projects/<hash>/memory ~/.claude/memory-backup-{timestamp}`
- **Never delete** memories tagged `type: user` without explicit user approval
- **Never delete** more than 30 memories in one run without explicit "delete all" confirmation
- **Never modify** `MEMORY.md` without a backup
- If a memory file has unrecognized frontmatter or no frontmatter, KEEP it and flag it for the user to inspect

## When NOT to trigger

- Memory file count <100
- The user has just added new memories in this session (let them stabilize)
- A prior cleanup ran in the last 7 days
