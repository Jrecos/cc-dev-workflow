---
name: capture-to-vault
description: End-of-cycle knowledge capture — scan a code repo (committed files + the current session) for durable decisions/learnings, draft schema-valid notes into a mapped Markdown vault, propose them for you to curate, then open a PR against the vault's main. Use when finishing a development branch, or when invoked as /speckit.capture or /capture-to-vault.
---

# capture-to-vault

The WRITE half of the knowledge flywheel. It **never writes to your vault directly** — it
distils candidate notes, lets you curate them, and opens a pull request you merge. It is
the **sole writer** into the vault.

## When to run

After you ship a feature (or any time), to graduate durable knowledge into the vault. Most
cycles produce nothing durable — an **empty proposal → skip is a valid, common outcome.**

## Contract (normative)

### 1. Resolve the target vault — from ONE file only

Read `.claude/vault-mapping.yml` at the code-repo root:

```yaml
vault_repo: <git URL of the vault>
project_path: 01-Projects/<project>      # where THIS project's notes live in the vault
client: <trust-domain, e.g. personal>    # a confidentiality boundary
```

Missing, malformed, or ambiguous → **ABORT with a report.** Never infer the vault from the
repo name, note content, or the conversation. Misrouting a note across trust-domains is a
confidentiality breach; the failure mode is always "stop and tell the human," never "guess."

### 2. Gather candidates from two sources

- **(a) Committed files — the reliable, reproducible record:** `specs/<feature>/spec.md`,
  `plan.md`, any decision stubs (`docs/decisions/*.md`), and the branch `git log`.
- **(b) The current session — a best-effort backstop** to catch decisions you didn't write
  down.

Extract candidate decisions/learnings from both. **Never store the raw transcript** — only
distilled candidates. Files are primary: re-running later, the session is gone; only the
files reproduce.

### 3. Fresh vault checkout

Clone, or `git fetch` + `git reset --hard origin/main`, into a cache dir. Never write on
top of a stale local copy.

### 4. Draft into the vault's structure

Route each candidate to its destination:

- **Project-bound** (`decision`, `learning`) → `01-Projects/<project>/Decisions/` or
  `.../Learnings/` (from `project_path`). A project owns its own decisions — never pooled
  at the root.
- **Cross-project / reusable** (`pattern`, `runbook`, `tool`) → top-level `Patterns/`,
  `Runbooks/`, `Tools/`.

Instantiate from the vault's `Templates/`; frontmatter must satisfy `.claude/schema.yml`
(invalid → reported, not merged). Filenames are timestamped (e.g.
`ADR-<YYYYMMDDHHMM>-<slug>.md`) so concurrent captures can't collide. Wire `[[wiki-links]]`
to related existing notes, append the project hub's recent-captures block, and update
`index.md` + `log.md`.

Frontmatter (short, reusable properties):

```yaml
type: decision          # decision · learning · pattern · runbook · tool
title: ...
status: active          # active · superseded
project: <project>
tags: [...]
source: <code-repo-url>@<commit>     # provenance
informed_by: ["[[...]]"]             # prior notes that shaped this
created: <date>
```

### 5. Propose & curate — the human gate

Show the human the candidate notes, each with the source it came from. They **keep · edit ·
drop** each one *before* anything is written. A zero-note result is a success. For a
decision caught only from the session, keeping it also writes a stub back into the code repo
(`docs/decisions/`) so the record is complete next time.

### 6. Propose, never push

Commit the kept notes to a `capture/<repo>-<feature>` branch, push, and open a PR against
the vault's `main` (`gh pr create`). The human reviews the diff and merges. On ANY failure
(push rejected, PR creation fails, validation fails): **report and stop — never fall back to
pushing `main` directly.** Run `git pull --rebase` before pushing; on conflict, stop and
report.

## Never

- Write to the vault's `main` directly, or auto-merge.
- Store secrets, raw transcripts, or content that crosses a trust-domain.
- Guess the vault when the mapping is missing or ambiguous.

## Notes

- Use a runtime timestamp source for IDs and `created`; don't hardcode dates.
- The retrieval step (finding related notes to link) uses whatever vault search is
  configured (e.g. an MCP endpoint over the vault); it is read-only.
