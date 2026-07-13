---
name: onboarding
description: Validate and install ALL prerequisites the dev workflow depends on — spec-kit core and its extensions (Superspec, Loop, Ralph, AIDE, git), the plugins/skills (superpowers, /code-review, /security-review), Semgrep MCP, and this repo's vault-mapping. Runs a read-only preflight, then installs — or gives the exact command for — whatever is missing.
when_to_use: Use to set up a new machine or repo for the workflow, to install the prerequisites, or to diagnose why a workflow step (e.g. Loop, review, capture) isn't available. Invoke as /dev-workflow:onboarding.
disable-model-invocation: true
allowed-tools: Bash(specify extension:*), Bash(claude mcp add:*), Bash(git ls-remote:*), Read, Write
---

# onboarding

Validate every prerequisite the workflow depends on, then install/wire what's missing.
**Validate before you change anything — show the plan and confirm before writing.** Full
design: [design.md](../../docs/design.md).

**Scope — the knowledge-track skills ship with THIS plugin** (installed once from the
`cc-dev-workflow` marketplace), so they are never copied into a project. What is installed
PER-PROJECT — so the repo is self-contained and travels to teammates/CI — is only:
spec-kit extensions in `.specify/`, the Semgrep MCP server in `.mcp.json`
(`--scope project`), and `.claude/vault-mapping.yml`. The base CLIs (git, gh, uv, `specify`)
and plugins are machine-level. (The dev-workflow plugin is the one-time bootstrap — install
it from the `cc-dev-workflow` marketplace; then run `/dev-workflow:onboarding` per project to
provision the rest.)

## 1 · Preflight (read-only)

```!
bash ${CLAUDE_SKILL_DIR}/scripts/preflight.sh
```

Combine the report above with what you can see directly in this session (the available
skills, plugins, and MCP servers) to fill the checklist below.

## 2 · Prerequisites checklist

### spec-kit core — *skills · self-hosted*
The spine: `specify` CLI + constitution · specify · clarify · plan · tasks · analyze ·
git-validate · git-commit. Install per github/spec-kit. Verify: `specify --version`,
`specify extension list`.

### spec-kit extensions — *self-hosted · PER-PROJECT (`.specify/`)*
- **Superspec** — brainstorm (the entry point in use); tasks/execute/review/status available.
- **Loop** — define · run · check · guard · status — the **Implement + Verify engine. REQUIRED.**
- **Ralph** — run · iterate — swappable engine alternative to Loop.
- **AIDE** — vision · roadmap · item — optional planning layer.
- **git** — validate · commit.

### plugins / skills — *external*
- **superpowers** — the engine Superspec drives (Anthropic-official plugin).
- **/code-review** — the 4-agent review plugin.
- **/security-review** — auth/secrets/data review (skill).

### MCP — *self-hosted · PER-PROJECT (`.mcp.json`)*
- **Semgrep MCP** — local static / security analysis (MIT).

### knowledge-track — *skills ship with the plugin · mapping is PER-PROJECT*
- **dev-workflow plugin installed** — it delivers the `capture-to-vault`, `prime-from-vault`,
  `speckit-capture`, and `onboarding` skills (the bootstrap; nothing to copy per project).
- repo: `.claude/vault-mapping.yml` present and the vault reachable.

## 3 · One-time setup per project (run from the repo root)

0. confirm the **dev-workflow plugin** is installed (the bootstrap that delivers the
   knowledge-track skills) — from the `cc-dev-workflow` marketplace
1. `specify extension add loop`  (→ `.specify/`; **Loop is required**)
2. `claude mcp add semgrep --scope project uvx semgrep-mcp --metrics off`  (→ `.mcp.json`)
3. wire Superspec → superpowers (symlink into `~/.agents/skills/`, or invoke the plugin
   skills directly — keep superpowers installed)
4. disable Ralph's `after_tasks` hook so it can't double-run
5. add `.claude/vault-mapping.yml` (enables capture/prime)

## 4 · Install reference — fix each gap (confirm first)

Work `FAIL`s, then `WARN`s. **"skill" = you can run it for the developer after confirming;
"dev" = show the command and let them run it** (interactive prompts, system installs, or
slash commands you can't call from Bash).

| Prerequisite | Scope | Command to install / fix | Who runs |
|---|---|---|---|
| **git** | machine | `brew install git` (macOS) or your OS package manager | dev |
| **gh** | machine | `brew install gh`, then `gh auth login` | dev (auth is interactive) |
| **uv** | machine | `curl -LsSf https://astral.sh/uv/install.sh \| sh` | dev |
| **spec-kit (`specify`)** | machine | `uv tool install specify-cli --from git+https://github.com/github/spec-kit.git@<latest-tag>` · verify `specify self check` | dev |
| **superpowers** | machine/user | `claude plugin marketplace add anthropics/claude-plugins-official`, then `/plugin install superpowers@claude-plugins-official` | skill adds marketplace; dev runs `/plugin install` |
| **/code-review, /security-review** | bundled | no install; ensure not turned off via `disableBundledSkills` | — |
| **extension** (loop / superspec / aide / ralph / git) | **project** `.specify/` | from the repo root: `specify extension add <name>` (`specify extension search` to browse) — **Loop is required** | skill |
| **Semgrep MCP** | **project** `.mcp.json` | `claude mcp add semgrep --scope project uvx semgrep-mcp --metrics off` | skill |
| **dev-workflow plugin** | machine/user | install from the `cc-dev-workflow` marketplace — it delivers the knowledge-track skills (`capture-to-vault`, `prime-from-vault`, `speckit-capture`, `onboarding`); nothing is copied per project | dev |
| **`vault-mapping.yml`** | **project** `.claude/` | create `.claude/vault-mapping.yml` (`vault_repo` / `project_path` / `client`); verify `git ls-remote <vault_repo>` | skill |
| **vault scaffolding** | vault repo (PR) | copy the shipped seed files from `${CLAUDE_PLUGIN_ROOT}/assets/vault-scaffold/` (`Templates/` + `schema.yml`) into the vault (as `Templates/` and `.claude/schema.yml`) — via a **PR, never push the vault's `main`** | skill |

For each gap: state the command, then — if it's a **skill** row — offer to run it and do so
only on confirmation; if it's a **dev** row, print the exact command for them to run. Re-run
the preflight (step 5) after installing.

## 5 · Re-run the preflight

Run step 1 again and report the final checklist.

## Principles

- **Validate before you install.** Never modify a repo or vault without showing the plan.
- **Never write to the vault's `main` directly** — scaffolding goes via a PR.
- A repo is either onboarded or it isn't — don't leave it half-configured.
