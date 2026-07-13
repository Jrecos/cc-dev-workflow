---
name: onboarding
description: Validate and set up the prerequisites for the knowledge-track skills — checks git and gh, that the skills are installed, and that the current repo has a valid .claude/vault-mapping.yml pointing at a reachable vault with the expected scaffolding. Then installs or creates whatever is missing, with confirmation.
when_to_use: Use to onboard a new repo to capture/prime, to install the prerequisites, or to diagnose why capture or prime are not working. Invoke as /onboarding.
disable-model-invocation: true
allowed-tools: Bash(git *), Bash(gh *), Bash(ln *), Bash(mkdir *)
---

# onboarding

Get a repo and its environment ready for the knowledge track: **validate every prerequisite,
then install or create what's missing.** Full design: [design.md](../../docs/design.md).

## 1 · Preflight (read-only)

```!
bash ${CLAUDE_SKILL_DIR}/scripts/preflight.sh
```

The report above lists every check as `[PASS]`, `[WARN]`, or `[FAIL]`. Work the `FAIL`s
first, then the `WARN`s. **Validate before you change anything — show the plan and get
confirmation before writing.**

## 2 · Fix each gap

**Tooling (`git`, `gh`)** — if missing, tell the user how to install (e.g. `brew install
git gh`). If `gh` is unauthenticated, have them run `gh auth login` (capture opens the vault
PR with `gh`).

**Skills not installed** — symlink them from this repo into the personal skills folder:

```
ln -s "$(pwd)/skills/<name>" ~/.claude/skills/<name>
```

for `capture-to-vault`, `prime-from-vault`, `speckit-capture`, and `onboarding`.

**No `.claude/vault-mapping.yml`** — create it for this repo. Ask the user for the vault repo
URL, the project path, and the trust-domain, then write:

```yaml
vault_repo: <git URL of the vault>
project_path: 01-Projects/<project>
client: <trust-domain, e.g. personal>
```

Confirm it resolves with `git ls-remote <vault_repo>`.

**Vault scaffolding missing** — ensure the target vault has: `Templates/` (one per note
type), `.claude/schema.yml`, `index.md`, `log.md`, and `01-Projects/<project>/` containing
`Decisions/`, `Learnings/`, and a hub `README.md`. Create only what's missing, and propose
it through the vault's normal **PR path — never push the vault's `main` directly.**

## 3 · Re-run the preflight

Run the script in step 1 again and confirm everything is `PASS`. Report the final checklist.

## Principles

- **Validate before you install.** Never modify a repo or vault without showing the plan.
- **Never write to the vault's `main` directly** — scaffolding goes via a PR.
- A repo is either onboarded or it isn't — don't leave it half-configured.
