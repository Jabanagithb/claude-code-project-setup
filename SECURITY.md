# Security Policy

## Supported versions

| Version | Supported |
|---------|-----------|
| 1.0.x   | ✅ |
| 0.4.x (upstream `tornikebolokadze1-cyber/claude-code-setup`) | ⚠️ Maintained upstream only — migrate via `./scripts/migrate-from-v0.4.sh` |
| 0.3.x and earlier | ❌ |

This project moves fast; only the latest minor release is supported for
security fixes. Users of older releases should upgrade; the upgrade path
is documented in `CHANGELOG.md`.

## Reporting a vulnerability

If you discover a security issue, please **do not open a public issue**.
Instead, email the maintainer with:

- A description of the issue
- Reproduction steps or a proof-of-concept (if safe to share)
- The impact you believe it has (RCE, credential leak, path traversal, etc.)
- Any suggested mitigation

Maintainer contact is in the GitHub repo profile.

Expect:

- **Acknowledgement within 48 hours**
- **Initial assessment within 7 days**
- **Patch within 14 days for critical issues**; longer for lower-severity

## Threat model — scaffolder delegation

`/project-setup` delegates project scaffolding to third-party community tools:

- `npx --yes create-next-app@latest`
- `pipx run cookiecutter <repo>`
- `npm create vite@latest`
- `npm create cloudflare@latest`

Running these commands executes arbitrary code from the npm / PyPI / GitHub
supply chain with the invoking user's privileges. Risks:

- Compromised upstream maintainer chain. Recent precedents include:
  - **tj-actions/changed-files** (March 2025) — GitHub Actions tag-rewriting attack that leaked CI secrets across thousands of repos
  - **lottie-player** (Oct 2024) — npm package compromise injecting wallet drainers
  - **ledger-connect-kit** (Dec 2023) — DNS hijack delivering malicious connector
- Typo-squatting packages
- Postinstall scripts with RCE primitives

### Mitigations in v1.0

- Claude must ask the user for consent before the first scaffolder invocation
  on a given machine (cached in `~/.claude/.consent-scaffolders.json`).
- Scaffolders run in a sibling temp directory, not the project root, with
  `--disable-git` / `--no-git` / `--skip-git` flags. Files are `rsync`-ed
  into the project root afterward.
- Fallback to frozen `archive/bootstrap-templates/` when scaffolder fails.
- The `dependency-auditor` subagent vets any new package addition against
  the floors in `rules/security.md` §9.1 (≥1000 weekly downloads, ≥12-month
  release history, no critical CVEs) before installation.

### Residual risks (user must accept)

- Package integrity is trusted at the registry level (no PGP verification).
- Cookiecutter templates from GitHub are not SHA-pinned (tracked in repo issues).
- Node's `postinstall` lifecycle scripts run by default (no `--ignore-scripts`).
- MCP servers (when configured via `.mcp.json` or `~/.claude.json`) run
  with full user privileges and can be a vector for the same supply-chain
  risks. See `rules/24-mcp-curation.md` for the curation guide and
  `--strict-mcp-config` for CI hardening.

If any of these are unacceptable for your threat model, use the fallback
path (`archive/bootstrap-templates/<stack>/`) instead of the scaffolder,
and pin MCP servers to known-good versions instead of `@latest`.

## Plugin distribution (NEW in v1.0)

This repo can be installed as a Claude Code plugin (`/plugin install`).
Marketplace installation does NOT add a new threat surface beyond what
the classic `install.sh` already does: the plugin manifest at
`.claude-plugin/plugin.json` declares the same files (rules, agents,
skills, hooks, commands) that install.sh copies. There is no
runtime-executed plugin code beyond what was already present.

That said, when third parties fork or republish this plugin, you ARE
trusting their fork. Pin to a specific commit SHA when installing from
non-canonical sources:

```
/plugin install github.com/<fork-owner>/<fork-name>@<sha>
```

## What is NOT a vulnerability

- A hook in `hooks/reference/` failing because its Python dependency is
  not installed — hooks are opt-in, and the user is expected to wire them
  manually per `hooks/README.md`.
- `archive/bootstrap-templates/**` being frozen at older dependency
  versions — archived templates are archetypes, not live code. Consumers
  who copy them must update dependencies themselves. Express was bumped
  to 5.1.0 in v1.0; the rest stay at their v0.4.1 versions.
- Dependabot alerts on `archive/**` — Dependabot is intentionally scoped
  away from archived paths.

## Security-adjacent rules

The `rules/security.md` file ships OWASP Top 10 guidance for downstream
projects. The repo itself eats this dogfood:

- `.gitignore` covers secrets, IDE, build artifacts
- `.github/workflows/ci.yml` runs secret scanning, least-privilege permissions
- `.gitleaks.toml` has custom rules for Telegram / n8n / Supabase / OpenAI / Anthropic / Cloudflare tokens
- `rules/24-mcp-curation.md` covers MCP server selection and `--strict-mcp-config` for CI

## History

- v0.4.0 — Delegation-based scaffolding introduced supply-chain surface.
- v0.4.1 — Threat model documented, consent protocol added, CI hardened.
- **v1.0.0 — Plugin distribution added, supply-chain examples refreshed (tj-actions/changed-files, lottie-player, ledger-connect-kit), MCP curation rule added, dependency-auditor subagent introduced.**
