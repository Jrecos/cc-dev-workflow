---
name: speckit-capture
description: Thin /speckit.capture alias that invokes the capture-to-vault skill, so end-of-cycle knowledge capture uses the same /speckit.* command vocabulary as the rest of the spec-kit flow. Carries no logic of its own.
---

# speckit-capture

A thin alias — it carries **no logic of its own.**

When invoked as `/speckit.capture`, run the **`capture-to-vault`** skill with the current
repo as context. Everything — vault resolution, candidate gathering, drafting, curation,
and the pull request — is defined by `capture-to-vault`.

This exists only so knowledge capture lives in the same `/speckit.*` vocabulary as every
other step in the workflow (muscle memory). If your harness has a real command/alias
mechanism, wire `/speckit.capture` to it there; otherwise this skill simply delegates.
