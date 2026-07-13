---
name: capture-to-vault
description: Distil a finished cycle's durable decisions and learnings from a code repo into a mapped Markdown vault and open a capture PR for review. Trigger on explicit "capture decisions", "record an ADR", or "open a capture PR" phrasing. Scans committed files plus the session, proposes candidate notes, and writes only what you keep — it is the sole writer to the vault and never pushes main. Invoked via /dev-workflow:capture-to-vault (alias /dev-workflow:speckit-capture).
when_to_use: Use after finishing or shipping a development branch, or when the user asks to capture decisions, record an ADR, open a capture PR, or update the knowledge base. Invoked via /dev-workflow:capture-to-vault (alias /dev-workflow:speckit-capture).
allowed-tools: Bash(git clone:*), Bash(git fetch:*), Bash(git add:*), Bash(git commit:*), Bash(git checkout:*), Bash(git push:*), Bash(gh pr create:*), Read, Write, Edit
---

# capture-to-vault

Propose durable knowledge into the vault; the user curates and merges. **Never write to the
vault directly — always via a PR.** Rationale and full design: [design.md](../../docs/design.md).

## Steps

1. **Resolve the vault** from `.claude/vault-mapping.yml` at the repo root — `vault_repo`,
   `project_path`, `client`. Missing, malformed, or ambiguous → **STOP and report**; never
   infer the vault from repo name, note content, or chat.
2. **Gather candidates** from two sources: (a) committed files — `spec.md`, `plan.md`,
   `docs/decisions/*.md`, and `git log` (the reliable, reproducible record); (b) the current
   session (a backstop for decisions not written down). Extract decisions/learnings only —
   **never store the raw transcript.**
3. **Fresh checkout** — always create a NEW unique temp dir and shallow-clone the vault into
   it: `git clone --depth 1 <vault_repo> <temp-dir>`. **All vault work happens inside that temp
   dir.** Never reuse a pre-existing checkout and never `git reset --hard` — a clean clone
   sidesteps the cold-start / stale-cache cases entirely.
4. **Draft into the structure**:
   - `decision` / `learning` → `01-Projects/<project>/Decisions/` or `.../Learnings/` (from `project_path`)
   - `pattern` / `runbook` / `tool` → top-level `Patterns/`, `Runbooks/`, `Tools/`
   Instantiate from the vault's `Templates/`; validate frontmatter against `.claude/schema.yml`
   (invalid → report, do not merge). Use timestamped filenames. Wire `[[links]]`; update
   `index.md`, `log.md`, and the project hub's recent-captures block.
5. **Propose and curate** — show each candidate with its source; the user keeps / edits /
   drops before anything is written. Zero notes is a valid result. For a session-only
   decision, keeping it also writes a stub back to `docs/decisions/` in the code repo.
6. **PR, never push main** — inside the temp-dir clone, commit kept notes to a
   `capture/<repo>-<feature>` branch and `git push` **only that branch** (never `main`), then
   `gh pr create` against the vault's `main`. The user reviews and merges. On any failure,
   **STOP and report** — never fall back to pushing `main`.

## Never

- Write to the vault's `main` directly, or auto-merge.
- Run `git reset --hard` anywhere, or operate on a pre-existing/vendored checkout — the vault
  is always a fresh clone in a temp dir.
- Store secrets, raw transcripts, or content that crosses a trust-domain.
- Proceed when the vault mapping is ambiguous.

## Notes

- Use a runtime timestamp for IDs and `created`; do not hardcode dates.
- Related-note lookup uses the vault's read-only search (e.g. an MCP endpoint).
