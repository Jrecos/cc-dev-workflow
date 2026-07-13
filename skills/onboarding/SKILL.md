---
name: onboarding
description: Validate and install ALL prerequisites the dev workflow depends on — spec-kit core and its extensions (Superspec, Loop, Ralph, AIDE, git), the plugins/skills (superpowers, /code-review, /security-review), Semgrep MCP, the knowledge-track skills, and this repo's vault-mapping. Runs a read-only preflight, then installs — or gives the exact command for — whatever is missing.
when_to_use: Use to set up a new machine or repo for the workflow, to install the prerequisites, or to diagnose why a workflow step (e.g. Loop, review, capture) isn't available. Invoke as /onboarding.
disable-model-invocation: true
allowed-tools: Bash(git *), Bash(gh *), Bash(specify *), Bash(claude *), Bash(ln *), Bash(mkdir *)
---

# onboarding

Validate every prerequisite the workflow depends on, then install/wire what's missing.
**Validate before you change anything — show the plan and confirm before writing.** Full
design: [design.md](../../docs/design.md).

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

### spec-kit extensions — *self-hosted (`specify extension add <name>`)*
- **Superspec** — brainstorm (the entry point in use); tasks/execute/review/status available.
- **Loop** — define · run · check · guard · status — the **Implement + Verify engine. REQUIRED.**
- **Ralph** — run · iterate — swappable engine alternative to Loop.
- **AIDE** — vision · roadmap · item — optional planning layer.
- **git** — validate · commit.

### plugins / skills — *external*
- **superpowers** — the engine Superspec drives (Anthropic-official plugin).
- **/code-review** — the 4-agent review plugin.
- **/security-review** — auth/secrets/data review (skill).

### MCP — *self-hosted*
- **Semgrep MCP** — local static / security analysis (MIT).

### knowledge-track — *this repo*
- skills: `capture-to-vault`, `prime-from-vault`, `speckit-capture`, `onboarding` — symlinked
  into `~/.claude/skills/`.
- repo: `.claude/vault-mapping.yml` present and the vault reachable.

## 3 · One-time setup per project

1. `specify extension add loop`
2. register Semgrep MCP: `claude mcp add semgrep uvx semgrep-mcp --metrics off` (in `.mcp.json`)
3. wire Superspec → superpowers (symlink into `~/.agents/skills/`, or invoke the plugin
   skills directly — keep superpowers installed)
4. disable Ralph's `after_tasks` hook so it can't double-run
5. add this repo's `.claude/vault-mapping.yml` (enables capture/prime)

## 4 · Install reference — fix each gap (confirm first)

Work `FAIL`s, then `WARN`s. **"skill" = you can run it for the developer after confirming;
"dev" = show the command and let them run it** (interactive prompts, system installs, or
slash commands you can't call from Bash).

| Prerequisite | Command to install / fix | Who runs |
|---|---|---|
| **git** | `brew install git` (macOS) or your OS package manager | dev |
| **gh** | `brew install gh`, then `gh auth login` | dev (auth is interactive) |
| **uv** | `curl -LsSf https://astral.sh/uv/install.sh \| sh` | dev |
| **spec-kit (`specify`)** | `uv tool install specify-cli --from git+https://github.com/github/spec-kit.git@<latest-tag>` · verify `specify self check` | dev |
| **extension** (loop / superspec / aide / ralph / git) | `specify extension search`, then `specify extension add <name>` — **Loop is required** | skill |
| **superpowers** | `claude plugin marketplace add anthropics/claude-plugins-official`, then `/plugin install superpowers@claude-plugins-official` | skill adds marketplace; dev runs `/plugin install` |
| **/code-review, /security-review** | bundled skills — no install; ensure they aren't turned off via `disableBundledSkills` | — |
| **Semgrep MCP** | `claude mcp add semgrep uvx semgrep-mcp --metrics off` | skill |
| **knowledge-track skills** | `ln -s "$(pwd)/skills/<name>" ~/.claude/skills/<name>` for each of the four | skill |
| **`vault-mapping.yml`** | create `.claude/vault-mapping.yml` (`vault_repo` / `project_path` / `client`); verify `git ls-remote <vault_repo>` | skill |
| **vault scaffolding** | ensure `Templates/`, `.claude/schema.yml`, `index.md`, `log.md`, `01-Projects/<project>/` (`Decisions/`, `Learnings/`, hub `README.md`) — via a **PR, never push the vault's `main`** | skill |

For each gap: state the command, then — if it's a **skill** row — offer to run it and do so
only on confirmation; if it's a **dev** row, print the exact command for them to run. Re-run
the preflight (step 5) after installing.

## 5 · Re-run the preflight

Run step 1 again and report the final checklist.

## Principles

- **Validate before you install.** Never modify a repo or vault without showing the plan.
- **Never write to the vault's `main` directly** — scaffolding goes via a PR.
- A repo is either onboarded or it isn't — don't leave it half-configured.
