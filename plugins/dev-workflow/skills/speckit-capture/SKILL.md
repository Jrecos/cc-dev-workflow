---
name: speckit-capture
description: Manual trigger that runs the capture-to-vault skill, keeping end-of-cycle knowledge capture in the same command family as the rest of the workflow. Invoke as /dev-workflow:speckit-capture.
disable-model-invocation: true
---

# speckit-capture

Invoke the **capture-to-vault** skill for the current repo. All behaviour — vault
resolution, scanning, drafting, curation, and the pull request — is defined there. This
alias exists only so you can trigger capture manually with `/dev-workflow:speckit-capture`.
