---
name: onboarding
description: (Later phase) Provision a code repo to participate in the knowledge track — write its .claude/vault-mapping.yml and ensure the target vault's scaffolding (Templates, schema, index, log, project folder). Use to onboard a new repo to capture/prime.
---

# onboarding

**Status: later phase — not built yet.** Design captured here so the scope is fixed.

Purpose: make joining the knowledge track a one-shot **standard** to adopt, instead of
hand-editing config per repo.

## What it will do

1. In the target **code repo**, write `.claude/vault-mapping.yml` (prompt for `vault_repo`,
   `project_path`, `client`; validate it resolves).
2. Ensure the **vault** has the expected scaffolding:
   - `Templates/` — one template per note type (decision, learning, pattern, runbook, tool),
   - `.claude/schema.yml` — the frontmatter contract,
   - `index.md` + `log.md`,
   - `01-Projects/<project>/` with `Decisions/`, `Learnings/`, and a hub `README.md`.
3. Verify alignment (mapping resolves, schema valid, folders present) and report.

## Principle

A repo is either **onboarded** (participates in capture/prime) or it isn't — there is no
nagging of repos that haven't opted in. Onboarding is how the standard propagates.
