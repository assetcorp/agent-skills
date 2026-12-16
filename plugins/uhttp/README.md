# uhttp plugin for Claude Code

This plugin gives Claude a skill for adding [uhttp](https://uhttp.sondelali.com) to an app. uhttp is an HTTP and WebSocket server for Node.js that runs on uWebSockets.js.

## What the skill covers

Claude can load the skill when you ask for an HTTP API, a WebSocket server, server-sent events, or file uploads in a Node.js app, when you want to move an app from Express, Fastify, or Hono, and when your project already depends on `@delali/uhttp`. The skill explains how to check that the machine can run uWebSockets.js, how you install it before Claude installs uhttp, and how to declare each part of a request that a route reads. It also holds reference pages on routes and middleware, validated request bodies, file uploads, WebSockets with pub/sub, worker threads, HTTPS and proxies, the optional middleware such as CORS, cookies, and rate limits, and migration from other frameworks.

## Install

In Claude Code, add this marketplace and install the plugin:

```text
/plugin marketplace add assetcorp/agent-skills
/plugin install uhttp@assetcorp
```

## What the plugin runs and fetches

The plugin holds one skill written as Markdown files. It has no hooks, MCP servers, or scripts, so it sends no data anywhere when Claude loads it.

When Claude follows the skill in your project, it can take these steps:

- Check the Node.js version, the platform, and the glibc version with `node`, and with `docker run` on a base image from one of your Dockerfiles.
- Change a Dockerfile whose base image uses Debian 12 or Alpine Linux to a Debian `trixie` image, because uWebSockets.js needs a newer glibc than those images hold.
- Ask you to install uWebSockets.js from its GitHub repository at a fixed tag, and give you the command for the project's package manager, because its author publishes it only on GitHub. With Yarn 4.14.0 or later, it also asks you to add the uWebSockets.js repository to the `approvedGitRepositories` list in `.yarnrc.yml`.
- Install `@delali/uhttp` from npm with the project's package manager once you confirm that uWebSockets.js is installed.
- Set `"type": "module"` in `package.json` and change `moduleResolution` in `tsconfig.json` when the project uses CommonJS.
- Read the documentation for the installed version at uhttp.sondelali.com, and read the package's type definitions from jsDelivr when Yarn Plug'n'Play keeps them inside an archive.
- Type-check the code, start the server, and send requests to it with `curl`, `fetch`, or a WebSocket, so that it can confirm that each route answers. When the code leaves out the `host` option, the server listens on every network interface while it runs, so other machines on your network can reach it.
- When you move an app from Express, Fastify, or Hono, start the old app to record the response of each route, replace its middleware packages with uhttp middleware, rewrite its tests, remove the old framework once those tests pass, and compare the new server's responses with the recorded ones.

Claude Code asks you before Claude runs each command, unless your permission settings already allow that command.

## Source and support

Every day, a workflow in [assetcorp/agent-skills](https://github.com/assetcorp/agent-skills) copies the skill into this plugin from the [uhttp repository](https://github.com/assetcorp/uhttp/tree/main/skills/uhttp), which holds its source. Other agents can install the same skill with `npx skills add assetcorp/uhttp`. Report a problem in the [uhttp issue tracker](https://github.com/assetcorp/uhttp/issues).

## License

The MIT License covers this plugin. The workflow copies the LICENSE file in this folder from the uhttp repository along with the skill.
