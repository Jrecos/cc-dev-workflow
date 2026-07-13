---
name: capture-to-vault
description: Distil a finished cycle's durable decisions and learnings from a code repo into a mapped Markdown vault and open a PR for review. Scans committed files plus the session, proposes candidate notes, and writes only what you keep — it is the sole writer to the vault and never pushes main.
when_to_use: Use after finishing or shipping a development branch, or when the user asks to capture decisions, record an ADR, or update the knowledge base. Also invoked via /speckit-capture.
allowed-tools: Bash(git *), Bash(gh *)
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
3. **Fresh checkout** — `git fetch` + `git reset --hard origin/main` into a cache dir.
4. **Draft into the structure**:
   - `decision` / `learning` → `01-Projects/<project>/Decisions/` or `.../Learnings/` (from `project_path`)
   - `pattern` / `runbook` / `tool` → top-level `Patterns/`, `Runbooks/`, `Tools/`
   Instantiate from the vault's `Templates/`; validate frontmatter against `.claude/schema.yml`
   (invalid → report, do not merge). Use timestamped filenames. Wire `[[links]]`; update
   `index.md`, `log.md`, and the project hub's recent-captures block.
5. **Propose and curate** — show each candidate with its source; the user keeps / edits /
   drops before anything is written. Zero notes is a valid result. For a session-only
   decision, keeping it also writes a stub back to `docs/decisions/` in the code repo.
6. **PR, never push** — commit kept notes to `capture/<repo>-<feature>`, then `gh pr create`
   against the vault's `main`. The user reviews and merges. On any failure, **STOP and
   report** — never fall back to pushing `main`. Run `git pull --rebase` before pushing.

## Never

- Write to the vault's `main` directly, or auto-merge.
- Store secrets, raw transcripts, or content that crosses a trust-domain.
- Proceed when the vault mapping is ambiguous.

## Notes

- Use a runtime timestamp for IDs and `created`; do not hardcode dates.
- Related-note lookup uses the vault's read-only search (e.g. an MCP endpoint).
