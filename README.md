# cc-dev-workflow — a Claude Code plugin marketplace

Delivers dev-workflow plugins for Claude Code. Add this marketplace once, then install the
plugins you want. Generic and public — no personal data.

## Add the marketplace + install

```text
/plugin marketplace add <owner>/cc-dev-workflow
/plugin install dev-workflow@cc-dev-workflow
```

CLI equivalent for the marketplace: `claude plugin marketplace add <owner>/cc-dev-workflow`.
After installing, run `/reload-plugins`. Update later with
`/plugin marketplace update cc-dev-workflow`.

## Plugins

| Plugin | What it delivers |
|---|---|
| **dev-workflow** | The knowledge track for spec-driven development: `/dev-workflow:onboarding` (validate/install every workflow prerequisite), `/dev-workflow:prime-from-vault` (read prior decisions into context), `/dev-workflow:capture-to-vault` (distil decisions into a vault via PR), `/dev-workflow:speckit-capture` (manual alias). See [`plugins/dev-workflow`](plugins/dev-workflow/). |

Future plugins land under `plugins/<name>/` and get an entry in
[`.claude-plugin/marketplace.json`](.claude-plugin/marketplace.json).

## Layout

```
cc-dev-workflow/
├── .claude-plugin/marketplace.json     # the marketplace catalog
└── plugins/
    └── dev-workflow/                    # one plugin
        ├── .claude-plugin/plugin.json
        ├── skills/                      # capture-to-vault, prime-from-vault, speckit-capture, onboarding
        └── docs/design.md
```

## License

MIT
