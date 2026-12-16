# uhttp plugin for Claude Code

This plugin gives Claude a skill for adding [uhttp](https://uhttp.sondelali.com) to an app. uhttp is an HTTP and WebSocket server for Node.js that runs on uWebSockets.js.

## What the skill covers

Claude can load the skill when you ask for an HTTP API, a WebSocket server, server-sent events, or file uploads in a Node.js app, when you want to move an app from Express, Fastify, or Hono, and when your project already depends on `@delali/uhttp`. The skill explains which systems can load uWebSockets.js, which packages a uhttp app depends on, and how to declare each part of a request that a route reads. It also holds reference pages on routes and middleware, validated request bodies, file uploads, WebSockets with pub/sub, worker threads, HTTPS and proxies, the optional middleware such as CORS, cookies, and rate limits, and migration from other frameworks.

## Install

In Claude Code, add this marketplace and install the plugin:

```text
/plugin marketplace add assetcorp/agent-skills
/plugin install uhttp@assetcorp
```

## What the plugin runs and fetches

The plugin holds one skill written as Markdown files. It has no hooks, MCP servers, or scripts, so it sends no data anywhere when Claude loads it.

The skill describes uhttp, the systems that it serves on, its API, and the rules that keep each route correct and safe. While Claude follows the skill, Claude can read the types of the uhttp package that your project uses, together with the documentation for that version at uhttp.sondelali.com.

## Source and support

Every day, a workflow in [assetcorp/agent-skills](https://github.com/assetcorp/agent-skills) copies the skill into this plugin from the [uhttp repository](https://github.com/assetcorp/uhttp/tree/main/skills/uhttp), which holds its source. Other agents can install the same skill with `npx skills add assetcorp/uhttp`. Report a problem in the [uhttp issue tracker](https://github.com/assetcorp/uhttp/issues).

## License

The MIT License covers this plugin. The workflow copies the LICENSE file in this folder from the uhttp repository along with the skill.
