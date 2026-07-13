---
name: onboarding
description: Provision a code repo to join the knowledge track — write its .claude/vault-mapping.yml and ensure the target vault's scaffolding (Templates, schema, index, log, project folder). Later phase — not yet implemented.
when_to_use: Use to onboard a new repo to capture and prime. Invoke as /onboarding.
disable-model-invocation: true
---

# onboarding

**Status: later phase — not built yet.** Scope fixed here. Full design:
[design.md](../../docs/design.md).

## Will do

1. Write `.claude/vault-mapping.yml` in the target repo (`vault_repo`, `project_path`,
   `client`) and validate it resolves.
2. Ensure the vault has: `Templates/` (one per note type), `.claude/schema.yml`, `index.md`,
   `log.md`, and `01-Projects/<project>/` with `Decisions/`, `Learnings/`, and a hub
   `README.md`.
3. Verify alignment (mapping resolves, schema valid, folders present) and report.

A repo is either onboarded or it isn't — un-onboarded repos are not nagged.
