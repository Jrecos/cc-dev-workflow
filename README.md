# cc-dev-workflow

Claude Code skills that weave a **knowledge track** into a spec-driven development
workflow: read prior knowledge in at the start, record decisions as you build, and capture
the durable ones back into a Markdown "second brain" you own.

Grounded in two ideas:

- **Kepano — "file over app":** your knowledge is plain Markdown in a git repo *you own*;
  the app is just a viewer.
- **Karpathy — the "LLM wiki":** the LLM does the bookkeeping (drafting, cross-linking);
  *you* curate and own the result.

This repo is **generic and carries no personal data** — you point the skills at your own
vault via a small per-repo config file.

## The five touchpoints

| Where | Skill | What it does |
|---|---|---|
| **Prime** (read) | `prime-from-vault` | before you spec, pull prior decisions/patterns for the topic into context |
| **Record** (continuous) | *(a habit)* | jot durable decisions into committed files as you build |
| **Capture** (write) | `capture-to-vault` | scan committed files + the session, draft candidate notes |
| **Curate** | `capture-to-vault` | keep / edit / drop each candidate — the human gate |
| **Merge** | `capture-to-vault` | open a PR against the vault's `main`; you review + merge |

- `speckit-capture` — a thin `/speckit-capture` alias to `capture-to-vault`.
- `onboarding` — validates **and installs every workflow prerequisite**: spec-kit core +
  extensions (Superspec, Loop, Ralph, AIDE, git), the plugins (superpowers, /code-review,
  /security-review), Semgrep MCP, the knowledge-track skills, and this repo's
  `vault-mapping.yml`. Bundles a read-only `scripts/preflight.sh`; run it to set up a
  machine/repo or to diagnose a missing step.

Each skill is a standard [Claude Code Agent Skill](https://code.claude.com/docs/en/skills)
(`SKILL.md` + frontmatter). The command is the directory name, so `capture-to-vault` →
`/capture-to-vault`, `speckit-capture` → `/speckit-capture`, etc.

## Connecting a code repo to a vault

Each code repo carries `.claude/vault-mapping.yml`:

```yaml
vault_repo: <git URL of your vault>
project_path: 01-Projects/<project>   # where THIS project's notes live in the vault
client: <trust-domain, e.g. personal> # a confidentiality boundary
```

The skills resolve the vault **only** from this file. Missing or ambiguous → they abort
rather than guess (so a note is never misrouted across trust-domains).

## Vault layout the skills write into

```
<vault>/
├── index.md                      catalog across everything
├── log.md                        append-only: every capture / prime
├── 01-Projects/
│   └── <project>/
│       ├── README.md             project hub (overview + recent captures)
│       ├── Decisions/            this project's ADRs   (per-project — never pooled)
│       └── Learnings/            this project's retros / gotchas
├── Patterns/                     cross-project reusable designs
├── Runbooks/                     cross-project operational procedures
├── Tools/                        cross-project tool conventions
├── Templates/                    one template per note type
└── .claude/schema.yml            frontmatter contract the skills validate against
```

**Project-bound** notes (decisions, learnings) live under each project; **cross-project**
reusable notes (patterns, runbooks, tools) are shared at the top level.

## The one principle

The `capture-to-vault` skill is the **single, auditable writer** into the vault. It never
pushes `main` directly — it always *proposes* via a PR you merge. Nothing else writes to
the vault.

## Install

**Scope: per-project.** Each repo carries its own copy of the skills (in `.claude/skills/`)
plus its `.mcp.json`, `.specify/` extensions, and `.claude/vault-mapping.yml`, so it is
self-contained and travels to teammates/CI.

1. **Bootstrap once** — make `/onboarding` available (personally, or package this repo as a
   plugin). Quickest personal bootstrap:
   ```bash
   ln -s "$PWD/skills/onboarding" ~/.claude/skills/onboarding
   ```
2. **Per project** — from the repo you want to onboard, run **`/onboarding`**. It validates
   every prerequisite and installs what's missing **at project scope**: spec-kit extensions,
   Semgrep MCP (`.mcp.json`), the knowledge-track skills (`.claude/skills/`), and the
   `vault-mapping.yml`.

Prefer everything personal instead? Symlink all four skills into `~/.claude/skills/`. See the
official [Agent Skills](https://code.claude.com/docs/en/skills) docs for plugin packaging.

## Design

Full design in [`docs/design.md`](docs/design.md).

## Status

Design complete; skills are being implemented (write + read halves first, onboarding
later). Nothing here is wired to a live vault.

## License

MIT
