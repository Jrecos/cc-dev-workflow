---
name: prime-from-vault
description: Start-of-cycle knowledge priming — before writing a spec or plan, query the mapped vault for prior decisions/patterns on the topic and read them into context, so a new feature starts informed instead of blank. Use at the start of Specify/Plan, or when invoked as /speckit.prime.
---

# prime-from-vault

The READ half of the knowledge flywheel. It pulls prior knowledge into the agent's context
so you don't start each feature from scratch. **No file is materialized** — the notes go
straight into context.

## When to run

At the start of a feature, before or during Specify and Plan.

## Procedure

1. **Resolve the vault** from `.claude/vault-mapping.yml` (same rule as capture — abort if
   missing or ambiguous).
2. **Form a query** from the feature idea / spec draft (topic, key nouns, the problem).
3. **Query the vault's retrieval endpoint** (a read-only search over the vault — keyword +
   semantic + links) for the most relevant prior notes: decisions, patterns, learnings,
   runbooks.
4. **Read the top relevant notes into context.** Prefer the catalog (`index.md`) plus a
   handful of full notes over dumping everything.
5. **Surface a short "prior art" summary** to the human (what already exists, what to reuse
   or avoid) and remember the note IDs so a later `capture-to-vault` can cite them via the
   `informed_by` property.

## Notes

- No `prior-art.md` is written: if the agent read the vault, it already *has* the context.
  Provenance is recorded later on the notes capture produces (`informed_by`).
- Returns little until the vault has a few cycles of notes in it — expected. The mechanism
  ships so the loop is closed from day one; value compounds as the vault fills.
- Read-only. This skill never writes to the vault.
