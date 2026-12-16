# Agent Skills

A collection of reusable skills that extend what LLM agents can do. Each skill teaches an agent how to handle a specific domain through structured markdown instructions, making them portable across any agent framework that supports skill files.

## Skills

| Skill | Description | Frameworks / References |
| ----- | ----------- | ----------------------- |
| [cli-builder](skills/cli-builder/) | Build CLIs that work for humans, agents, and automation. Includes a 12-point machine-friendly checklist covering non-interactive design, structured output, actionable errors, idempotency, and piping support. | Click/Typer (Python), Commander (Node.js/TS), Cobra (Go), Clap (Rust) |
| [narsil](plugins/narsil/skills/narsil/) | Add search to an app with [Narsil](https://narsil.sondelali.com), an open source distributed search engine, with full-text, vector, hybrid, and geosearch on a cluster that partitions and replicates each index, or on an engine embedded in TypeScript, Rust, Python, or Go. | TypeScript, Rust, Python, Go, HTTP |
| [sirannon](plugins/sirannon/skills/sirannon/) | Add a database to an app with [Sirannon](https://sirannon.sondelali.com), an open source distributed database that stores its data in SQLite, with a separate database for each tenant or AI agent, read replicas that take over when the primary fails, live queries, and offline sync. | Node.js, browsers, React Native, HTTP and WebSocket |
| [uhttp](plugins/uhttp/skills/uhttp/) | Add an HTTP and WebSocket server to a Node.js app with [uhttp](https://uhttp.sondelali.com), or move an app to it from Express, Fastify, or Hono. | Node.js on uWebSockets.js |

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

Claude Code users can also install a skill as a plugin when the skill has one, and then update it with `claude plugin update`. This repository is a Claude Code plugin marketplace called `assetcorp`, and the [plugins](plugins/) folder holds one plugin for each of those skills. Add the marketplace in Claude Code, then install a plugin by its name:

```text
/plugin marketplace add assetcorp/agent-skills
/plugin install <plugin>@assetcorp
```

Run `.github/scripts/validate-plugins.sh` with Claude Code installed to check the marketplace and every plugin before you push.

## Skills from product repositories

Some skills live in the repository of the product that they teach, so that a change to a skill can merge in the same pull request as the code that it describes:

| Skill | Product repository |
| ----- | ------------------ |
| narsil | [assetcorp/narsil](https://github.com/assetcorp/narsil/tree/main/skills/narsil) |
| sirannon | [assetcorp/sirannon-db](https://github.com/assetcorp/sirannon-db/tree/main/skills/sirannon) |
| uhttp | [assetcorp/uhttp](https://github.com/assetcorp/uhttp/tree/main/skills/uhttp) |

Every day, the [Sync Product Skills](.github/workflows/sync-product-skills.yml) workflow copies each of these skills from the `main` branch of its repository. When the files differ, the workflow raises the plugin's patch version and opens or updates one pull request. Edit one of these skills in its product repository, because the next sync replaces any change that someone makes under `plugins/*/skills`. When you need a change that hasn't reached this repository yet, install the skill from its product repository, for example with `npx skills add assetcorp/narsil`.

## License

[MIT](LICENSE). Each plugin folder under [plugins/](plugins/) holds the license of its product repository, which covers the skill in that folder.
