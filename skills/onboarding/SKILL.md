---
name: onboarding
description: Validate and install ALL prerequisites the dev workflow depends on — spec-kit core and its extensions (Superspec, Loop, Ralph, AIDE, git), the plugins/skills (superpowers, /code-review, /security-review), Semgrep MCP, the knowledge-track skills, and this repo's vault-mapping. Runs a read-only preflight, then guides installing and wiring whatever is missing.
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

## 4 · Fix each gap (confirm first)

Work `FAIL`s, then `WARN`s:

- **missing extension** → `specify extension add <name>` (Loop is required).
- **Semgrep MCP** → `claude mcp add semgrep uvx semgrep-mcp --metrics off`.
- **superpowers / review plugins** → install per their marketplace; confirm they appear in
  the available skills.
- **knowledge-track skills** → symlink from this repo:
  `ln -s "$(pwd)/skills/<name>" ~/.claude/skills/<name>`.
- **no `vault-mapping.yml`** → create it (ask for `vault_repo`, `project_path`, `client`),
  then confirm with `git ls-remote <vault_repo>`.
- **vault scaffolding** → ensure `Templates/`, `.claude/schema.yml`, `index.md`, `log.md`,
  and `01-Projects/<project>/` (`Decisions/`, `Learnings/`, hub `README.md`). Propose via a
  **PR — never push the vault's `main` directly.**

## 5 · Re-run the preflight

Run step 1 again and report the final checklist.

## Principles

- **Validate before you install.** Never modify a repo or vault without showing the plan.
- **Never write to the vault's `main` directly** — scaffolding goes via a PR.
- A repo is either onboarded or it isn't — don't leave it half-configured.
