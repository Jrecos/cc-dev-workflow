# The knowledge track — design

The source of truth for these skills. Generic: it describes the mechanism, not any one
person's vault.

## Foundations

- **Kepano ("file over app").** Durable knowledge must be *files you control, in formats
  easy to read* — plain Markdown in a git repo you own. The editor/search app is
  replaceable; the files are the source of truth.
- **Karpathy ("LLM wiki").** The LLM does the *bookkeeping* — drafting notes, wiring
  cross-references — while the human sources, explores, and curates. "The LLM is the
  programmer; the wiki is the codebase."

Three layers (Karpathy) map onto this design:

| Layer | Here |
|---|---|
| Raw sources (immutable — read, never edited) | the code repo's committed files (spec / plan / git log) |
| The wiki (LLM-written Markdown you own) | the vault |
| The schema (keeps the LLM disciplined) | the vault's `Templates/` + `schema.yml` + this design |

## Two kinds of knowledge → the vault structure

- **Project-bound** (decisions, learnings) live **under each project**
  (`01-Projects/<project>/Decisions|Learnings/`). Every project owns its own decisions;
  they are never pooled into one folder.
- **Cross-project / reusable** (patterns, runbooks, tools) live at the **top level**,
  deliberately shared — their value is being reused across projects.

`index.md` (catalog) and `log.md` (append-only audit) are the Karpathy navigation spine.
Every note carries short, reusable frontmatter properties (Kepano-style); folders stay
shallow and navigation leans on properties + `[[links]]`.

### Note types

| type | lives in | scope |
|---|---|---|
| `decision` | `01-Projects/<p>/Decisions/` | per-project |
| `learning` | `01-Projects/<p>/Learnings/` | per-project |
| `hub` | `01-Projects/<p>/README.md` | per-project |
| `pattern` | `Patterns/` | shared / reusable |
| `runbook` | `Runbooks/` | shared / reusable |
| `tool` | `Tools/` | shared / reusable |

### Frontmatter

```yaml
type: decision            # decision · learning · pattern · runbook · tool
title: ...
status: active            # active · superseded
project: <project>        # which project it belongs to (→ its folder)
tags: [...]
source: <code-repo-url>@<commit>   # provenance back to the code repo
informed_by: ["[[...]]"]           # prior notes that shaped this (priming citation)
created: <date>
```

## The flow (both halves ship together)

### READ — `prime-from-vault`

At the start of a feature (Specify/Plan), query the vault for prior decisions/patterns on
the topic and read them **directly into the agent's context** — no `prior-art.md` file. If
the agent read the vault, it already has the context. Provenance is recorded later via the
`informed_by` property on whatever the cycle produces. Returns little until the vault has
content; ships anyway so the loop is closed from day one.

### Record — the one habit

Capture reads the **repo**, not the conversation. So write each durable decision into a
committed file *when you make it* — a 3-line ADR stub, a note in `plan.md`, or a real
commit message. This is continuous, not a single step. Capture also scans the live session
as a **backstop**, but the file is the reliable, reproducible record.

### WRITE — `capture-to-vault`

Trigger: model-invocable (auto-detected at Ship, or any time), but **human-curated** — the
skill never writes without the propose/curate gate below. The skill:

1. **Resolves the vault** from `.claude/vault-mapping.yml` only; ambiguous → abort.
2. **Gathers candidates** from committed files (reliable) + the session (backstop). Never
   stores the raw transcript.
3. **Fresh vault checkout**, then **drafts** each candidate into its type destination from
   `Templates/`, validating frontmatter against `schema.yml`; wires `[[links]]`, updates
   `index.md` + `log.md` + the project hub.
4. **Proposes & you curate** — keep / edit / drop each candidate before anything is
   written. A zero-note cycle is a success, not a miss.
5. **Opens a PR** against the vault's `main`; you review + merge. The skill is the sole
   writer and never pushes `main` directly.

## Why human-curated, not a daemon

Most branches produce nothing durable. Auto-writing on every merge would flood the vault
with low-signal notes (degrading its search) and drop the confidentiality check. Detection
**is** automatic — capture is model-invocable — but the **write is never silent**: it always
passes through the propose/curate human gate before a note lands in a PR.

## Delivery model — the plugin ships the skills

The **`dev-workflow` plugin delivers the skills** (`capture-to-vault`, `prime-from-vault`,
`onboarding`, …) once, at the harness level. Skills are **never** copied or symlinked into a
project's `.claude/skills/`. Onboarding provisions only **per-project config**:

- `.specify/` extensions (the spec-kit hooks for this repo),
- `.mcp.json` (Semgrep),
- `.claude/vault-mapping.yml` (which vault this repo writes to).

The vault's `Templates/` + `schema.yml` are shipped as **plugin seeds**
(`assets/vault-scaffold/`) and installed into the target vault by onboarding, so the schema
`capture-to-vault` validates against is real from the first cycle.

## Build plan

- **Phase 0** — prototype capture + prime end-to-end on a throwaway repo/vault until clean.
- **Phase 1 (MVP)** — both halves: `capture-to-vault` (write) + `prime-from-vault` (read),
  the `speckit-capture` command (`/dev-workflow:speckit-capture`), the vault
  structure/templates seeds, and a hand-written `vault-mapping.yml`. The flywheel closes here.
- **Phase 2** — the `onboarding` skill: provisions a repo's **per-project config**
  (`.specify/` extensions, `.mcp.json`, `.claude/vault-mapping.yml`) and installs the vault
  scaffold from `assets/vault-scaffold/`. It does **not** copy skills into the project — the
  plugin already delivers those. How the standard propagates.

**Not building:** an auto-write daemon; auto-merge or direct push to the vault; a forced
retro every cycle; new note types beyond the above; copying per-feature docs into the vault;
per-project copies of the skills (the plugin delivers them once).
