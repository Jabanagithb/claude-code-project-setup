## Phase 2: Idea Definition & Technology Selection

This phase starts when the user describes what they want to build.
It happens AFTER infrastructure is ready, in a natural conversation flow.

**Phase 0/1 provide these variables:**
- `PROJECT_MODE`: `NEW_PROJECT` | `EXISTING_PROJECT`
- `DETECTED_STACK`: object with `language`, `framework`, `database`, `packageManager`, `projectApproach`
- `PHASE1_CHANGES`: list of what Phase 1 added/fixed

---

### 2.1 — Wait for User's Idea

**IF NEW_PROJECT:**
Do NOT ask proactively. Wait for the user to describe their idea.
When they do, proceed to 2.2 Signal Detection.

**IF EXISTING_PROJECT with DETECTED_STACK (at least `language` is not null):**
Skip 2.1–2.5 entirely. Jump directly to **2.6-E (Existing Project Confirmation)**.

**IF EXISTING_PROJECT without clear DETECTED_STACK (language is null):**
Ask in plain English:
"I found a project, but couldn't detect the tech stack. What language/framework are you using?"
Then proceed to 2.6-E with user-provided info.

---

### 2.2 — Signal Detection (internal — do not show to user)

> **EXISTING_PROJECT: skip this step entirely.**

From the user's description, detect:

| Signal | Keywords |
|--------|----------|
| Type: Web | "website", "page", "application", "dashboard", "shop" |
| Type: Bot | "bot", "telegram", "discord" |
| Type: Automation | "automatically", "every day", "when X happens" |
| Type: AI Agent | "AI", "agent", "will analyze", "will summarize" |
| Users needed | "users", "registration", "account", "customers" |
| Database needed | "save", "products", "orders", "list", "data" |
| Real-time | "chat", "live", "notification", "in real time" |
| Public | "public", "for everyone", "on the internet" |

---

### 2.3 — Follow-up Questions (Georgian)

> **EXISTING_PROJECT: skip this step entirely.**

Ask ONE question at a time. Wait for each answer. Maximum 3 follow-ups.
Skip any that were already answered in the user's description.

Follow-up A (if Users unclear):
"Will users need to register and log in?"
→ [yes] / [no] / [don't know yet]

Follow-up B (if Data unclear):
"Do you need to store data? (products, orders, posts...)"
→ [yes] / [no]

Follow-up C (if Audience unclear):
"Who will use it?"
→ [just me] / [my team] / [public — anyone]

---

### 2.4 — Tech Selection Mode

> **EXISTING_PROJECT: skip this step entirely. Tech stack is already detected or user-provided.**

"Should Claude pick the best stack, or do you want to choose?"
→ [Let Claude choose] ← default, recommended for non-coders
→ [I'll choose myself] → show tech stack menu

**IF user picks "I'll choose myself":**

Show this menu in plain English:

```
Pick the tech stack:

📋 Programming language:
  1. JavaScript / TypeScript
  2. Python
  3. Go
  4. Other (write in)

🧱 Framework:
  [Based on language choice:]
  JS/TS: 1. Next.js  2. React  3. Express  4. Hono  5. Astro  6. none
  Python: 1. FastAPI  2. Django  3. Flask  4. none
  Go: 1. Standard library  2. Gin  3. Echo  4. none

🗄️ Database:
  1. Supabase (PostgreSQL)
  2. MongoDB
  3. SQLite
  4. MySQL/PostgreSQL (self-hosted)
  5. don't need it

🚀 Deployment:
  1. Vercel
  2. Railway
  3. Cloudflare
  4. Docker (self-hosted)
  5. don't know yet

⚙️ Approach:
  1. code only
  2. n8n only
  3. hybrid (code + n8n)
```

Store selections in DETECTED_STACK with the same field names used by auto-detection.
Proceed to 2.6-N confirmation with user's choices.

---

### 2.5 — Auto-Selection Matrix (when user picks "Let Claude choose")

> **EXISTING_PROJECT: skip this step entirely.**

| Description signals | Stack |
|---|---|
| Web + users + data | Next.js + Supabase + Vercel |
| Web + no users + no data | Next.js + Vercel (static) |
| Web + e-commerce | Next.js + Supabase + Stripe + Vercel |
| Telegram bot | Python + python-telegram-bot + Railway |
| Telegram bot + data | Python + python-telegram-bot + Supabase + Railway |
| Simple automation ("when X do Y") | n8n workflow |
| Complex automation (many steps) | n8n + Code nodes |
| AI chatbot (simple) | n8n + AI nodes |
| AI chatbot (RAG/memory) | Python + LangChain + Supabase pgvector |
| AI agent (tool-using) | Python + LangChain/LangGraph |
| API/backend only | FastAPI + Supabase + Railway |
| Data pipeline/scraping | n8n + Firecrawl |
| Content pipeline | n8n (use existing AI Pulse pattern) |

### n8n vs Code vs Hybrid Decision (internal logic)

```
1. IF needs visible UI (website, dashboard)           → CODE
2. IF connecting services ("when X, do Y")            → N8N
3. IF simple AI + standard APIs                       → N8N with AI nodes
4. IF complex AI (RAG, memory, custom tools)          → CODE (Python)
5. IF website + background automations                → HYBRID
6. IF bot + side automations                          → HYBRID
7. DEFAULT                                            → HYBRID
```

SCALABILITY CHECK:
- IF expected users > 10,000 → prefer CODE over N8N
- IF data volume > 100GB → prefer CODE with proper DB
- IF real-time processing needed → CODE (N8N has latency)
- IF budget is $0 and simple → N8N (free tier covers it)

When recommending n8n:
- Check if user has an n8n instance configured in CLAUDE.md global rules
- Default instance: your-n8n-instance.example.com
- Ask: "Should I deploy to your n8n instance? (your-n8n-instance.example.com)" — let user confirm or provide different URL

---

### 2.6 — Confirmation (MANDATORY — never skip)

There are TWO variants of this step.

---

#### 2.6-N — Confirmation for NEW_PROJECT

Present the plan in plain language WITH DETAILED EXPLANATIONS for every choice.
The user must understand WHY each technology was chosen. Speak in plain English.

**Template:**

```
Here is what I will build:

📋 Project: [one-line summary]

🏗️ What I'll create:
  - [Component 1]: [plain language what it does]
  - [Component 2]: [plain language what it does]

💻 Programming language: [Language]
  Why: [explanation]

🧱 Framework: [Framework]
  Why: [explanation]

🗄️ Database: [Database]
  Why: [explanation]

🚀 Server/hosting: [Deploy target]
  Why: [explanation]

⚙️ Approach: [code / n8n / hybrid]
  Why: [explanation]

💰 Cost: [cost breakdown]

🔄 Alternatives (if you want to change):
  - [alternatives with when they're better]

Do you agree?
  → [yes, let's build it]
  → [change something]
  → [explain more]
```

---

#### 2.6-E — Confirmation for EXISTING_PROJECT

Present what was detected and what Phase 1 already did. Speak in plain English.

**Template:**

```
What I found in your project:

💻 Programming language: [DETECTED_STACK.language or "not found"]
🧱 Framework: [DETECTED_STACK.framework or "not found"]
🗄️ Database: [DETECTED_STACK.database or "not found"]
📦 Package manager: [DETECTED_STACK.packageManager or "not found"]
⚙️ Approach: [DETECTED_STACK.projectApproach — code / n8n / hybrid]

Infrastructure improvements (Phase 1):
  - ✅ [what was added in PHASE1_CHANGES]

Want me to add or change anything?
  → [yes, everything is correct]
  → [change something]
  → [explain more]
```

**IF user says "change something":**
Let them correct any detected values. Update DETECTED_STACK accordingly, then re-present 2.6-E.

---

### 2.7 — Build (after user confirms)

Use TodoWrite to track all tasks. Mark each done as completed.

**Consent Rule for Phase 2.7:** No dependencies may be installed and no system-level tools (husky, pre-commit) may be configured without explicit user consent, regardless of NEW_PROJECT or EXISTING_PROJECT mode. Always ask first, then act.

**IMPORTANT:** Every sub-step has TWO paths. The EXISTING_PROJECT path is NON-DESTRUCTIVE: it merges, adds missing pieces, and never overwrites.

---

#### 2.7.1 — Update CLAUDE.md

**IF NEW_PROJECT:**
Add the chosen tech stack, architecture details, and project-specific rules.

**IF EXISTING_PROJECT:**
MERGE with existing CLAUDE.md — never overwrite.
1. Read the existing CLAUDE.md fully.
2. ADD only missing sections (Tech Stack, Build/Run Commands, Testing Commands).
3. UPDATE sections only if they contain placeholder text ("TODO", "TBD", empty sections).
4. NEVER modify sections that contain real user-written content.

---

#### 2.7.2 — Update .claude/settings.json

**IF NEW_PROJECT:**
Add stack-specific allowed commands:
```json
"{package-manager} test",
"{package-manager} run lint",
"{package-manager} run build",
"{package-manager} run dev"
```

**IF EXISTING_PROJECT:**
DEEP_MERGE — add stack-specific commands ONLY if not already present. NEVER remove existing entries.

**IMPORTANT:** Phase 1 may have already modified this file. Read the CURRENT file from disk (post-Phase-1 version), not the original. This builds on top of what Phase 1 wrote.

---

#### 2.7.3 — Scaffolding (delegate to community tools, then layer Claude Code conventions on top)

**v0.4 change, corrected in v0.4.1:** `/project-setup` delegates
scaffolding to the canonical community tool for each stack, then layers
Claude Code conventions (`CLAUDE.md`, `.claude/rules/`, hooks, CI) on top.
The delegation map below was rewritten after adversarial audit revealed
5 of 9 rows were broken in v0.4.0 (wrong flags, placeholder defaults,
non-empty-dir prompts). See `archive/README.md` for background.

##### 2.7.3.a — Pre-flight checks (run these BEFORE any scaffolder)

Every scaffolder delegation has preconditions. Run this pre-flight BEFORE
invoking the scaffolder. Abort to `archive/bootstrap-templates/<stack>/`
fallback if any check fails.

```bash
# Node-based scaffolders (Next.js, Vite, Cloudflare Worker, Express)
node --version    # need ≥ 20.19 for Vite 7, ≥ 18.18 for Next 16
npm --version     # need ≥ 10
# Python-based scaffolders (FastAPI cookiecutter)
python --version  # need ≥ 3.11
pipx --version    # must be installed and on PATH
git --version     # need ≥ 2.30
```

Additionally:

- **cwd MUST be prepared for scaffolder**. Phase 1 has already written
  `.claude/`, `.github/`, `CLAUDE.md`, `.gitignore` to the project root.
  Most scaffolders refuse to run in a non-empty directory OR will offer
  to overwrite. Solution: run the scaffolder in a temp directory, then
  `rsync -a --ignore-existing` the result into the project root. This
  preserves Phase 1's files and adds the scaffolder's output.
- **Git is initialized by Phase 1**, so pass each scaffolder's "skip
  git init" flag. Flag names vary per scaffolder — see the matrix below.

##### 2.7.3.b — Delegation matrix (April 2026, validated flags)

| Detected stack | Canonical command (non-interactive) | Notes |
|---|---|---|
| Next.js webapp | `npx --yes create-next-app@latest PROJECT_NAME --ts --tailwind --eslint --app --src-dir --import-alias "@/*" --use-npm --turbopack --disable-git --skip-install --yes` | Flag `--disable-git` (NOT `--no-git`). `--eslint` + `--turbopack` required in 16.x to avoid prompts. Scaffold into sibling dir `PROJECT_NAME`, then rsync in (see 2.7.3.c). |
| Vite SPA (React) | `npm create vite@latest PROJECT_NAME -- --template react-ts --skip-git` + `cd PROJECT_NAME && npm install` | Node ≥ 20.19 required (Vite 7). Scaffold to sibling dir, then rsync. |
| FastAPI backend | **Do NOT use cookiecutter with `--no-input`** — it produces placeholder project "Name of the project". Instead pass overrides: `pipx run cookiecutter gh:arthurhenrique/cookiecutter-fastapi --no-input --output-dir .. project_name="$PROJECT_NAME" full_name="$GIT_USER_NAME" email="$GIT_USER_EMAIL"`. If pipx missing → fall back to `archive/bootstrap-templates/fastapi-backend/`. |
| Cloudflare Worker | `npm create cloudflare@latest PROJECT_NAME -- --type=hello-world --lang=ts --no-git --no-deploy --accept-defaults` | `--lang=ts` (NOT `--ts`). `--accept-defaults` suppresses deploy/git prompts. |
| Express backend | Copy `archive/bootstrap-templates/express-backend/` THEN `npm install`. Do NOT run `npm init -y` (would clobber the template's `package.json`). No mature community scaffolder. |
| AI agent (LangChain/LangGraph) | Copy `archive/bootstrap-templates/ai-agent/`. Template pins LangChain ≥ 1.1; ensure `requirements.txt` reflects current 1.x API (`langchain.agents` not `langgraph.prebuilt`). |
| Telegram bot | Copy `archive/bootstrap-templates/telegram-bot/`. Template pins python-telegram-bot ≥ 22.0 (v21.x is EOL). |
| n8n workflow | Copy `archive/bootstrap-templates/n8n-workflow/`. Validate JSON with `n8n_validate_workflow` before deploying. |
| Hybrid (code + n8n) | **Two-step, confirm-before-each**: (1) ask user "Which code stack + n8n?"; (2) run code scaffolder as above and commit checkpoint; (3) THEN copy `archive/bootstrap-templates/n8n-workflow/workflows/` into `./workflows/`. |

##### 2.7.3.c — Execution protocol (binding)

1. **Ask user ONCE before scaffolder runs.** Use this exact English text:
   > "I plan to run the official scaffolder ({tool-name}). It will download code from npm/GitHub from a third-party maintainer. This will take ~2 minutes. Should I proceed?"
   > → [yes] / [no, do not run it]
2. **If user declines** → skip scaffolder, use `archive/bootstrap-templates/<stack>/` directly.
3. **Scaffold into a sibling directory**, not `.`:
   ```bash
   # Example for Next.js
   cd ..
   npx --yes create-next-app@latest "$PROJECT_NAME" ... (flags above)
   rsync -a --ignore-existing "$PROJECT_NAME"/ "$ORIGINAL_CWD"/
   rm -rf "$PROJECT_NAME"
   cd "$ORIGINAL_CWD"
   ```
   This preserves Phase 1's `.claude/`, `.github/`, `CLAUDE.md`, `.gitignore` while adding the scaffolder's source files.
4. **If scaffolder exits non-zero OR prompts interactively** (SIGPIPE detected on stdin): cancel, fall back to archived template, warn the user: "The official scaffolder failed; using our frozen template (2026-04)."
5. **If user Ctrl-C's during scaffolder**: delete the sibling directory, leave `.` untouched, report to user.
6. **After scaffolder success**, run `git add -A && git commit -m "CHECKPOINT: scaffolder output — WORKING"` per rule 01 (scaffolders were run with `--disable-git`/`--no-git`/`--skip-git`, so we create the checkpoint here).
7. **Log the exact command** in `docs/decisions/002-scaffolding.md` for reproducibility.

##### 2.7.3.d — Archived-template fallback (always works, no network)

When a scaffolder is unavailable (new stack, offline, upstream breakage,
pre-flight failure), copy directly from `~/.claude/archive/bootstrap-templates/<stack>/`.
Archived templates are frozen at v0.3.0 state and do not receive dependency
updates. Warn the user:
> "Could not run official scaffolder; using archived template (frozen 2026-04). You may need to update dependencies manually."

##### 2.7.3.e — Novel stack (no delegation, no archived template)

Follow MANDATORY research-first protocol:

1. WebSearch "[framework/type] project structure best practices 2026"
2. Use `context7` MCP for up-to-date documentation
3. Read at least 2-3 authoritative sources
4. Create structure based on research
5. Write working starter code (entry point + health check)
6. Verify it works (install → build → run → check)

**IMPORTANT:** Never generate source code from memory alone for unfamiliar project types.

##### 2.7.3.f — Threat model for delegation (disclose to user when first invoked)

`npx --yes` and `pipx run` execute third-party code with the user's privileges.
The first time `/project-setup` proposes a scaffolder on a given
machine, Claude MUST state this risk in plain language (rule 06, destructive
actions). If the user accepts, cache the consent in
`~/.claude/.consent-scaffolders.json` so the warning doesn't repeat on every run.

**Note:** If this step requires installing dependencies via `npm install` or
`pip install`, defer to step 2.7.8 for permission. Scaffolder commands in the
matrix are considered first-class scaffolding; additional installs are not.

**IF EXISTING_PROJECT:**

| Config file | Action if EXISTS | Action if MISSING |
|---|---|---|
| `tsconfig.json` / `jsconfig.json` | SKIP | Create with stack defaults |
| `.eslintrc.*` / `eslint.config.*` | SKIP | Create with stack defaults |
| `.prettierrc.*` | SKIP | Create with stack defaults |
| `pytest.ini` / `pyproject.toml` [tool.pytest] | SKIP | Add pytest config |
| `Dockerfile` | SKIP | Do NOT create (ask first) |
| `docker-compose.yml` | SKIP | Do NOT create (ask first) |
| `.env.example` | DEEP_MERGE — add missing vars | Create with stack placeholders |

---

#### 2.7.4 — Security Libraries

**IF NEW_PROJECT:**
Present the security packages that will be added and ask for confirmation before installing, even in NEW_PROJECT mode:
- **Node.js (Express):** helmet, express-rate-limit, cors
- **Node.js (Next.js):** configure built-in security headers in next.config.js
- **Python:** python-dotenv, pydantic

**IF EXISTING_PROJECT:**
1. Read dependency manifest
2. Compare against recommended security packages
3. If missing packages, ASK before installing:
```
These security libraries are missing from your project:
  - [package1]: [plain-language what it does]
  - [package2]: [plain-language what it does]

Install them? [yes / no / explain more]
```
Only install if the user confirms.

---

#### 2.7.5 — CI/CD

**IF NEW_PROJECT:**
Replace the placeholder `ci.yml` (written by Phase 1) with a stack-specific
pipeline. Generate the pipeline inline based on the detected stack:

- **Node-based (Next.js, Vite, Express, Cloudflare Worker):** `node -v`
  check, `npm ci`, `npm run lint`, `npm test`, `npm run build`. Cache `~/.npm`.
- **Python-based (FastAPI, AI agent, Telegram bot):** `python -m pip install
  -r requirements.txt` (or `uv sync`), `ruff check`, `pytest`. Cache `~/.cache/pip`.
- Always add: `actions/checkout@v4` with `fetch-depth: 0`, gitleaks secret scan,
  `permissions: { contents: read }` block.
- Reference model: this repo's own `.github/workflows/ci.yml` is a valid
  working example to adapt from.

**IF EXISTING_PROJECT:**
- If workflows exist and cover CI + security → SKIP
- If specific workflows missing → ASK to add them
- If no workflows exist → create stack-specific pipelines

---

#### 2.7.6 — .vscode/

**IF NEW_PROJECT:**
Create `.vscode/extensions.json` and `.vscode/settings.json` inline with
stack-specific recommended extensions. Baseline (all stacks): `dbaeumer.vscode-eslint`,
`esbenp.prettier-vscode`, `streetsidesoftware.code-spell-checker`. Python stacks
add `ms-python.python`, `charliermarsh.ruff`. TS stacks add
`bradlc.vscode-tailwindcss` for Next.js/Vite. Settings: `editor.formatOnSave: true`,
`editor.codeActionsOnSave: { "source.fixAll.eslint": true }`.

**IF EXISTING_PROJECT:**
DEEP_MERGE — add missing stack-specific settings and extensions without overwriting existing preferences.

---

#### 2.7.7 — Source Code

**IF NEW_PROJECT:**
- Working entry point (not empty placeholders)
- /health endpoint or equivalent
- Basic middleware/setup placeholders
- At least 1 passing test

**IF EXISTING_PROJECT:**
- NEVER create src/ structure if code already exists
- NEVER add starter/boilerplate code
- NEVER move or reorganize existing files
- The ONLY allowed addition: offer a `/health` endpoint if it's an API project without one

---

#### 2.7.8 — Dependencies

**IF NEW_PROJECT:**
Ask: "Should I install dependencies?"
Only install if confirmed. After install: run audit.

**IF EXISTING_PROJECT:**
1. Check what's already installed
2. Suggest only MISSING dev dependencies (test framework, linter, formatter)
3. Present grouped with descriptions
4. Only install what the user selects

---

#### 2.7.9 — Pre-commit Hooks

**IF NEW_PROJECT:**
Ask before setting up hooks: 'Should I install pre-commit hooks? This automatically checks code before each commit. [yes / no]'
If confirmed:
Node.js: `npx husky init` + lint-staged
Python: `pre-commit install`

**IF EXISTING_PROJECT:**
- If hooks already configured (.husky/, .pre-commit-config.yaml, lefthook.yml) → SKIP
- If NOT configured → ASK to set up

---

#### 2.7.10 — Documentation

**IF NEW_PROJECT:**
- Update architecture.md with actual architecture
- Update README.md with badges, commands, structure
- Create ADR: 002-tech-stack-choice.md

**IF EXISTING_PROJECT:**
- NEVER overwrite existing docs
- Add `docs/decisions/002-tech-stack-confirmed.md` only if no tech stack ADR exists
- Do NOT create architecture.md or README.md for existing projects

---

#### 2.7.11 — Commit

**IF NEW_PROJECT:**
```bash
git add -A  # Safe because this is a new empty project with no pre-existing files
git commit -m "feat: add {tech-stack} application structure

Co-Authored-By: Claude Opus 4.7 (1M context) <noreply@anthropic.com>"
```

**IF EXISTING_PROJECT:**
```bash
# Stage only files created/modified by /setup (from PHASE1_CHANGES + Phase 2 changes)
# NEVER use git add -A on existing projects
git add [each file from PHASE1_CHANGES and Phase 2 changes]
git commit -m "CHECKPOINT: enhance {tech-stack} project configuration

What was done: Claude Code setup added infrastructure improvements and missing tooling
Files changed: [list only new/modified files]
Status: WORKING

Co-Authored-By: Claude Opus 4.7 (1M context) <noreply@anthropic.com>"
```

---

### 2.8 — Post-Build Summary

#### 2.8-N — Post-Build Summary for NEW_PROJECT (Georgian)

```
✅ project "{name}" ready!

📁 Structure:
   {actual tree output}

🛡️ Three layers of protection:
   ✅ Pre-commit hooks — automatic lint + secret scan
   ✅ GitHub Actions — CI/CD + CodeQL security
   ✅ .claude/rules/ — rules that govern Claude's behavior

🚀 How to start working:
   Just tell Claude what you want; for example:
   - "Create a homepage with logo and menu"
   - "Add a sign-up form"
   - "Create an API endpoint for the product list"

🆘 If something breaks:
   - "undo the last change"
   - "something broke, fix it"
   - "restore the last working version"
```

#### 2.8-E — Post-Build Summary for EXISTING_PROJECT (Georgian)

```
✅ Project "{name}" was augmented!

📋 What was added:
   [list of new files/configs created]

🔄 What was updated:
   [list of files that were merged/enhanced]

⏭️ What was not changed:
   [list of user's existing files that were preserved]

🛡️ Protection:
   ✅ [security items added]

🚀 How to continue working:
   Everything still works the same as before.
   Claude now better understands your project's structure.
   Just tell me what you want to do.

🆘 If something breaks:
   - "undo the last change"
   - "something broke, fix it"
   - "restore the last working version"
```

---

### Post-Build Verification

**IF NEW_PROJECT:**
1. Start the dev server
2. Take a screenshot of the running app
3. Show the user: "Here is how your new project looks:"
4. Ask: "Does this look right?"

**IF EXISTING_PROJECT:**
1. IF project has a dev server → start it, take screenshot, verify nothing broke
2. IF project has tests → run them, report results
3. IF nothing to verify → "Project is ready. The changes only affect configuration."

---

### User Feedback

After showing the summary, ask:
"Anything to change? Rate the structure 1-10."
Save the rating to auto-memory for future improvements.

---

## For N8N-ONLY Projects

### NEW_PROJECT — N8N Only

If the auto-selection determined pure n8n:

Skip source code generation. Instead:
1. Create a `workflows/` directory with template JSON
2. Create documentation on how to import to n8n
3. Reference the user's n8n instance
4. Create webhook endpoint documentation
5. Infrastructure from Phase 1 is already in place

Summary:
```
✅ n8n project "{name}" ready!

📁 Workflow templates: workflows/
🔗 n8n instance: your-n8n-instance.example.com

🚀 Next step:
   "Transfer this workflow to my n8n"

🆘 If something breaks:
   - "undo the last change"
   - "something broke, fix it"
   - "restore the last working version"
```

### EXISTING_PROJECT — N8N Only

1. Check if `workflows/` directory exists — do NOT recreate existing templates
2. Check for n8n documentation — add only if missing
3. Verify n8n instance reference in CLAUDE.md

Summary:
```
✅ n8n project "{name}" was augmented!

📋 What was added: [list]
⏭️ What was not changed: Your existing workflows are untouched
🔗 n8n instance: [confirmed URL]

🆘 If something breaks:
   - "undo the last change"
   - "something broke, fix it"
   - "restore the last working version"
```

---

## For HYBRID Projects

### NEW_PROJECT — HYBRID

Create both:
1. Code structure (src/) for the application part
2. Workflows reference (workflows/) for the n8n part
3. Integration documentation (how code calls n8n webhooks and vice versa)

Summary:
```
✅ Hybrid project "{name}" is ready!

📁 Code part: src/ — application structure
📁 n8n part: workflows/ — automation templates
📁 Integration: docs/ — how code and n8n interact

🚀 Next step:
   Tell Claude what you want to build — the code part or an n8n workflow.

🆘 If something breaks:
   - "undo the last change"
   - "something broke, fix it"
   - "restore the last working version"
```

### EXISTING_PROJECT — HYBRID

Detect which parts exist:

**Case A: Code exists, n8n part missing**
- Treat code part as EXISTING_PROJECT (merge, don't overwrite)
- ASK: "Should I add the n8n workflow part? [yes / no]"

**Case B: N8N exists, code part missing**
- Treat n8n part as existing (don't touch workflows)
- ASK: "Should I add the code part? [yes / no]"

**Case C: Both exist**
- Treat BOTH as existing — merge/enhance only
- Check for integration documentation, add if missing

Summary:
```
✅ Hybrid project "{name}" was augmented!

📋 Code part: [what was added/merged]
📋 n8n part: [what was added/merged]
📋 Integration: [integration docs status]
⏭️ What was not changed: [preserved items]

🆘 If something breaks:
   - "undo the last change"
   - "something broke, fix it"
   - "restore the last working version"
```

---

## Decision Flow Summary

```
/setup invoked
    │
    ├── Phase 0: Detect Mode
    │   ├── Empty directory → NEW_PROJECT
    │   └── Has files → EXISTING_PROJECT → Audit → Report → Confirm
    │
    ├── Phase 1: Infrastructure (conditional per item)
    │   ├── NEW: create everything from scratch
    │   └── EXISTING: skip OK, merge INCOMPLETE, create MISSING, fix MISCONFIGURED
    │
    └── Phase 2: Tech Stack & Build
        ├── NEW: ask idea → detect signals → select tech → confirm → build
        └── EXISTING: detect stack → confirm → enhance (non-destructive)
```
