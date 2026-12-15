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

This repository is also a Claude Code plugin marketplace called `assetcorp`. It lists three plugins, each of which holds one skill:

| Plugin | What Claude learns |
| ------ | ------------------ |
| [narsil](plugins/narsil/) | Add search to an app with [Narsil](https://narsil.sondelali.com), embedded from TypeScript, Rust, Python, or Go, or served over HTTP. |
| [sirannon](plugins/sirannon/) | Add a [Sirannon](https://sirannon.sondelali.com) SQLite database to an app, embedded or served over HTTP and WebSocket. |
| [uhttp](plugins/uhttp/) | Add an HTTP and WebSocket server to a Node.js app with [uhttp](https://uhttp.sondelali.com), or move an app to it from Express, Fastify, or Hono. |

Add the marketplace in Claude Code, then install the plugins that you want:

```text
/plugin marketplace add assetcorp/agent-skills
/plugin install narsil@assetcorp
/plugin install sirannon@assetcorp
/plugin install uhttp@assetcorp
```

The three skills are maintained in [assetcorp/narsil](https://github.com/assetcorp/narsil/tree/main/skills/narsil), [assetcorp/sirannon-db](https://github.com/assetcorp/sirannon-db/tree/main/skills/sirannon), and [assetcorp/uhttp](https://github.com/assetcorp/uhttp/tree/main/skills/uhttp). Every day, the [Sync Product Skills](.github/workflows/sync-product-skills.yml) workflow copies each skill from its repository's `main` branch, raises the plugin's patch version when the files differ, and opens or updates one pull request. Edit a skill in its product repository, because the next sync replaces any change made under `plugins/*/skills`. `npx skills add assetcorp/agent-skills` also lists these three copies, so install them with `npx skills add assetcorp/narsil`, `npx skills add assetcorp/sirannon-db`, and `npx skills add assetcorp/uhttp` when you need a change that the sync hasn't merged yet.

Run `.github/scripts/validate-plugins.sh` with Claude Code installed to check the marketplace and all three plugins before you push.

## License

[MIT](LICENSE). Each plugin under [plugins/](plugins/) carries the license of its product repository in its folder: the Apache License, Version 2.0, for narsil and sirannon, and the MIT License for uhttp.
