# Agent Skills

A collection of reusable skills that extend what LLM agents can do. Each skill teaches an agent how to handle a specific domain through structured markdown instructions, making them portable across any agent framework that supports skill files.

## Skills

| Skill | Description | Frameworks / References |
| ----- | ----------- | ----------------------- |
| [cli-builder](skills/cli-builder/) | Build CLIs that work for humans, agents, and automation. Includes a 12-point machine-friendly checklist covering non-interactive design, structured output, actionable errors, idempotency, and piping support. | Click/Typer (Python), Commander (Node.js/TS), Cobra (Go), Clap (Rust) |
| [narsil](plugins/narsil/skills/narsil/) | Add search to an app with [Narsil](https://narsil.sondelali.com), embedded from TypeScript, Rust, Python, or Go, or served over HTTP, with full-text, faceted, semantic, and hybrid search. | TypeScript, Rust, Python, Go, HTTP |
| [sirannon](plugins/sirannon/skills/sirannon/) | Add a [Sirannon](https://sirannon.sondelali.com) SQLite database to an app, embedded in a Node.js process or served over HTTP and WebSocket. | Node.js, browsers, React Native, HTTP and WebSocket |
| [uhttp](plugins/uhttp/skills/uhttp/) | Add an HTTP and WebSocket server to a Node.js app with [uhttp](https://uhttp.sondelali.com), or move an app to it from Express, Fastify, or Hono. | Node.js on uWebSockets.js |

## Installation

Install any skill from this repo using [`npx skills`](https://github.com/vercel-labs/skills):

```bash
# Install a specific skill
npx skills add assetcorp/agent-skills --skill cli-builder

# Install all skills from this repo
npx skills add assetcorp/agent-skills --all

# Install to a specific agent
npx skills add assetcorp/agent-skills --skill narsil -a claude-code -a codex -a cursor
```

The CLI detects skills, copies the files locally, and makes them available to your agent. It works with Claude Code, Codex, Cursor, GitHub Copilot, OpenCode, and other compatible agents.

## Claude Code plugins

Claude Code users can also install the Narsil, Sirannon, and uhttp skills as plugins, which Claude Code keeps up to date. This repository is a Claude Code plugin marketplace called `assetcorp`, and each plugin holds one skill:

| Plugin | What it adds |
| ------ | ------------ |
| [narsil](plugins/narsil/) | The narsil skill |
| [sirannon](plugins/sirannon/) | The sirannon skill |
| [uhttp](plugins/uhttp/) | The uhttp skill |

Add the marketplace in Claude Code, then install the plugins that you want:

```text
/plugin marketplace add assetcorp/agent-skills
/plugin install narsil@assetcorp
/plugin install sirannon@assetcorp
/plugin install uhttp@assetcorp
```

Run `.github/scripts/validate-plugins.sh` with Claude Code installed to check the marketplace and all three plugins before you push.

## Where the Narsil, Sirannon, and uhttp skills come from

The three skills are maintained in [assetcorp/narsil](https://github.com/assetcorp/narsil/tree/main/skills/narsil), [assetcorp/sirannon-db](https://github.com/assetcorp/sirannon-db/tree/main/skills/sirannon), and [assetcorp/uhttp](https://github.com/assetcorp/uhttp/tree/main/skills/uhttp). Every day, the [Sync Product Skills](.github/workflows/sync-product-skills.yml) workflow copies each skill from its repository's `main` branch, raises the plugin's patch version when the files differ, and opens or updates one pull request. Edit a skill in its product repository, because the next sync replaces any change made under `plugins/*/skills`. When you need a change that the sync hasn't merged yet, install the skill from its product repository with `npx skills add assetcorp/narsil`, `npx skills add assetcorp/sirannon-db`, or `npx skills add assetcorp/uhttp`.

## License

[MIT](LICENSE). Each skill under [plugins/](plugins/) carries the license of its product repository in its plugin folder: the Apache License, Version 2.0, for narsil and sirannon, and the MIT License for uhttp.
