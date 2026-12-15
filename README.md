# Agent Skills

A collection of reusable skills that extend what LLM agents can do. Each skill teaches an agent how to handle a specific domain through structured markdown instructions, making them portable across any agent framework that supports skill files.

## Skills

| Skill | Description | Frameworks / References |
| ----- | ----------- | ----------------------- |
| [cli-builder](skills/cli-builder/) | Build CLIs that work for humans, agents, and automation. Includes a 12-point machine-friendly checklist covering non-interactive design, structured output, actionable errors, idempotency, and piping support. | Click/Typer (Python), Commander (Node.js/TS), Cobra (Go), Clap (Rust) |

## Installation

Install any skill from this repo using [`npx skills`](https://github.com/vercel-labs/skills):

```bash
# Install a specific skill
npx skills add assetcorp/agent-skills --skill cli-builder

# Install all skills from this repo
npx skills add assetcorp/agent-skills --all

# Install to a specific agent
npx skills add assetcorp/agent-skills --skill cli-builder -a claude-code -a codex -a cursor
```

The CLI detects skills, copies the files locally, and makes them available to your agent. It works with Claude Code, Codex, Cursor, GitHub Copilot, OpenCode, and other compatible agents.

## Claude Code plugins

This repository is also a Claude Code plugin marketplace called `assetcorp`. It lists two plugins, each of which holds one skill:

| Plugin | What Claude learns |
| ------ | ------------------ |
| [narsil](plugins/narsil/) | Add search to an app with [Narsil](https://narsil.sondelali.com), embedded from TypeScript, Rust, Python, or Go, or served over HTTP. |
| [sirannon](plugins/sirannon/) | Add a [Sirannon](https://sirannon.sondelali.com) SQLite database to an app, embedded or served over HTTP and WebSocket. |

Add the marketplace in Claude Code, then install the plugins that you want:

```text
/plugin marketplace add assetcorp/agent-skills
/plugin install narsil@assetcorp
/plugin install sirannon@assetcorp
```

The two skills are maintained in [assetcorp/narsil](https://github.com/assetcorp/narsil/tree/main/skills/narsil) and [assetcorp/sirannon-db](https://github.com/assetcorp/sirannon-db/tree/main/skills/sirannon). Every day, the [Sync Product Skills](.github/workflows/sync-product-skills.yml) workflow copies each skill from its repository's `main` branch, raises the plugin's patch version when the files differ, and opens or updates one pull request. Edit a skill in its product repository, because the next sync replaces any change made under `plugins/*/skills`. `npx skills add assetcorp/agent-skills` also lists these two copies, so install them with `npx skills add assetcorp/narsil` and `npx skills add assetcorp/sirannon-db` when you need a change that the sync hasn't merged yet.

Run `.github/scripts/validate-plugins.sh` with Claude Code installed to check the marketplace and both plugins before you push.

## License

[MIT](LICENSE), except for the plugins under [plugins/](plugins/), which carry the Apache License, Version 2.0, in their folders.
