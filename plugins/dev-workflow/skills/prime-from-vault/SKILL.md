---
name: prime-from-vault
description: Before writing a spec or plan, query the mapped vault for prior decisions and patterns on the topic and read the relevant notes into context, so a new feature starts informed instead of blank. Read-only — never writes to the vault.
when_to_use: Use at the start of a feature (Specify/Plan), or when the user asks what prior art or past decisions exist on a topic. Also invoked via /dev-workflow:prime-from-vault.
allowed-tools: Bash(git clone:*), Bash(git fetch:*), Read, Grep
---

# prime-from-vault

Pull prior knowledge into context so a cycle doesn't start blank. **Read-only.** Rationale
and full design: [design.md](../../docs/design.md).

## Steps

1. **Resolve the vault** from `.claude/vault-mapping.yml` (same as capture; STOP if ambiguous).
   Read the `vault_repo` git URL.
2. **Fetch the vault** as a fresh read-only shallow clone into a temp dir:
   `git clone --depth 1 <vault_repo> <temp-dir>`. Never `reset`, never push — this working
   copy is throwaway and the skill writes nothing back.
3. **Search locally** with `Grep`: match the feature's topic/nouns against `index.md` and the
   note bodies for relevant decisions, patterns, learnings, and runbooks. Prefer `index.md` +
   a handful of full notes over dumping everything.
4. **Read** the top matching notes into context.
5. **Summarize** the prior art for the user (what exists, what to reuse or avoid), and
   remember the note IDs so a later capture can cite them via the `informed_by` property.

## Notes

- No `prior-art.md` file — reading the vault already puts the context in the session.
- Returns little until the vault has a few cycles of notes in it; that is expected.
