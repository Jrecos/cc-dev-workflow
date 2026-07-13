# dev-workflow

A Claude Code plugin: skills that weave a **knowledge track** into a spec-driven development
workflow — read prior knowledge in, record decisions as you build, and capture the durable
ones into a Markdown "second brain" you own.

Grounded in two ideas:

- **Kepano — "file over app":** your knowledge is plain Markdown in a git repo *you own*.
- **Karpathy — the "LLM wiki":** the LLM does the bookkeeping; *you* curate and own the result.

Generic — you point the skills at your own vault via a small per-repo config file.

## Install

Delivered through the `cc-dev-workflow` marketplace (see the repo-root README):

```text
/plugin marketplace add Jrecos/cc-dev-workflow
/plugin install dev-workflow@cc-dev-workflow
```

Then `/reload-plugins`. Plugin skills are **namespaced by the plugin name**, so the commands
are `/dev-workflow:onboarding`, `/dev-workflow:capture-to-vault`, etc.

**Bootstrap:** run `/dev-workflow:onboarding` from a repo — it validates every prerequisite
and installs what's missing at **project scope** (spec-kit extensions, Semgrep MCP,
`vault-mapping.yml`).

## The five touchpoints

| Where | Command / skill | What |
|---|---|---|
| **Seed** (one-time import) | `/dev-workflow:seed-vault` | brownfield import — mirror or distil a repo's existing docs into the vault via a review PR |
| **Prime** (read) | `/dev-workflow:prime-from-vault` | pull prior decisions/patterns for the topic into context before you spec |
| **Record** (continuous) | *(a habit)* | jot durable decisions into committed files as you build |
| **Capture** (write) | `/dev-workflow:capture-to-vault` | scan committed files + the session, draft candidate notes |
| **Curate** | *(same skill)* | keep / edit / drop each candidate — the human gate |
| **Merge** | *(same skill)* | open a PR against the vault's `main`; you review + merge |

`/dev-workflow:speckit-capture` is a manual alias to `capture-to-vault`.

## Connecting a code repo to a vault

Each code repo carries `.claude/vault-mapping.yml`:

```yaml
vault_repo: <git URL of your vault>
project_path: 01-Projects/<project>   # where THIS project's notes live in the vault
client: <trust-domain, e.g. personal> # a confidentiality boundary
```

The skills resolve the vault **only** from this file; missing/ambiguous → they abort rather
than guess.

## Vault layout the skills write into

```
<vault>/
├── index.md · log.md              catalog + append-only audit
├── 01-Projects/<project>/
│   ├── README.md                  project hub
│   ├── Decisions/                 this project's ADRs   (per-project — never pooled)
│   └── Learnings/                 this project's retros / gotchas
├── Patterns/ · Runbooks/ · Tools/ cross-project reusable notes
├── Templates/                     one template per note type
└── .claude/schema.yml             frontmatter contract the skills validate against
```

The `capture-to-vault` skill is the **single, auditable writer** into the vault — it never
pushes `main`, only proposes via a PR you merge.

## Design

Full design in [`docs/design.md`](docs/design.md).

## License

MIT
