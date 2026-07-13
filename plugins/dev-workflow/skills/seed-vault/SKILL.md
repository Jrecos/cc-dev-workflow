---
name: seed-vault
description: One-time brownfield import — mirror or distil a code repo's EXISTING documentation (default docs/) into the mapped Markdown vault so it's browsable in Obsidian, via a review PR. Companion to capture-to-vault, which handles NEW decisions per cycle; seed-vault handles the pre-existing backlog. Re-runnable as a re-sync. Invoked via /dev-workflow:seed-vault.
when_to_use: Use once when connecting an established repo that already has substantial docs to the vault — trigger on "seed the vault", "import existing docs", "bring the docs into Obsidian", "migrate documentation to the vault", or "backfill the knowledge base". Not for capturing new decisions after a cycle (use capture-to-vault). Invoked via /dev-workflow:seed-vault.
disable-model-invocation: true
allowed-tools: Bash(git clone:*), Bash(git fetch:*), Bash(git add:*), Bash(git commit:*), Bash(git checkout:*), Bash(git push:*), Bash(gh pr create:*), Read, Write, Grep
---

# seed-vault

Import a repo's existing documentation backlog into the vault; the user reviews and merges.
**Never write to the vault directly — always via a PR.** Rationale and full design:
[design.md](../../docs/design.md).

The repo's docs stay **canonical** — many projects have AI agents that read `docs/` — this
skill MIRRORS them into the vault for browsing, so the two can drift. Re-run to re-sync;
use `capture-to-vault` for new decisions going forward.

## Steps

1. **Resolve the vault** from `.claude/vault-mapping.yml` at the repo root — `vault_repo`,
   `project_path`, `client`. Missing, malformed, or ambiguous → **STOP and report**; never
   infer the vault from repo name, note content, or chat (the cross-trust-domain
   confidentiality firebreak).
2. **Choose the source set** — default `docs/**`. Always EXCLUDE transient/tooling paths:
   `.specify/`, `specs/`, `.claude/`, `node_modules/`, `dist/`, `build/`, `.git/`, and
   lockfiles — these are working artifacts, not docs to browse. Show the resolved source
   globs and let the user adjust (add/remove paths) before proceeding.
3. **Pick the mode** — from the `mode` argument; default **mirror**:
   - **mirror** (default): copy the doc tree into `project_path`
     (`01-Projects/<project>/`) PRESERVING its folder structure so it's browsable in
     Obsidian and relative links between docs keep working.
   - **distill**: create/extend the project hub and distil only key architecture
     decisions into schema-valid notes (`decision` type, per design.md — instantiate from
     the vault's `Templates/`, validate against `.claude/schema.yml`); LINK the remaining
     docs by repo path/URL instead of copying them. Leaner, higher-signal.
4. **Fresh vault checkout** — always create a NEW unique temp dir and shallow-clone the
   vault into it: `git clone --depth 1 <vault_repo> <temp-dir>`. **All vault work happens
   inside that temp dir.** Never reuse a pre-existing checkout, never `git reset --hard`,
   and never operate on the current code repo's working tree.
5. **Safety pass before writing** — over the candidate files:
   - secret-scan (private-key blocks, API keys, tokens, credential-looking strings) —
     **skip** matching files, flag them in the plan, and do not import them;
   - skip binaries and large assets;
   - warn about image/asset links that point OUTSIDE the doc root (they won't resolve in
     the vault).
6. **Place and wire** — write under `project_path`; create or append the project hub
   `README.md`; add the project and its imported docs to the vault root `index.md`; append
   a dated line to `log.md` recording the import (source repo, file count, mode).
7. **Propose, then human** — before writing anything, show a PLAN: source globs,
   destination path, file count, mode, and everything skipped or flagged (secrets,
   binaries, external asset links). Proceed only on confirmation.
8. **PR, never push main** — inside the temp-dir clone, commit to a `seed/<repo>` branch,
   `git push` **only that branch** (never `main`), then `gh pr create` against the vault's
   `main`. The user reviews and merges. On ANY failure, **STOP and report** — never fall
   back to pushing `main`.
9. **Re-runnable** — a second run is a re-sync: overwrite changed files at their existing
   vault paths, add new ones, never duplicate; note the re-sync in `log.md`.

## Never

- Write to the vault's `main` directly, or auto-merge.
- Import secrets, or content that crosses a trust-domain — abort on an ambiguous mapping.
- Copy `node_modules/`, build output, `.git/`, or the spec-kit working artifacts
  (`.specify/`, `specs/`).
- Run `git reset --hard` anywhere, or operate on the current repo — the vault is always a
  fresh clone in a temp dir.

## Notes

- Use a runtime timestamp for the `log.md` entry and any note `created` dates; do not
  hardcode dates.
- Zero files imported (everything excluded or flagged) is a valid outcome — report it and
  open no PR.
