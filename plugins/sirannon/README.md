# Sirannon plugin for Claude Code

This plugin gives Claude a skill for adding a [Sirannon](https://sirannon.sondelali.com) database to an app. Sirannon is an open source distributed database that stores its data in SQLite. A primary sends every change to its read replicas, and with an etcd coordinator an in-sync replica takes over when the primary fails. An app can embed Sirannon in its process, or serve it over HTTP and WebSocket to apps in any language.

## What the skill covers

Claude can load the skill when you ask for a database, persistent storage, a database per tenant or per AI agent, live queries, offline sync between devices and a server, or backups, and when your project already depends on `@delali/sirannon-db`. The skill explains how to choose between an embedded database and a server, and which driver to install for Node.js, the browser, Bun, or React Native with Expo. It also holds reference pages on migrations, change subscriptions and live queries, encryption, backups and restores, offline device sync, and replication with failover.

## Install

In Claude Code, add this marketplace and install the plugin:

```text
/plugin marketplace add assetcorp/agent-skills
/plugin install sirannon@assetcorp
```

## What the plugin runs and fetches

The plugin holds one skill written as Markdown files. It has no hooks, MCP servers, or scripts, so it sends no data anywhere when Claude loads it.

When Claude follows the skill in your project, it can take these steps:

- Install `@delali/sirannon-db` and the packages that a feature needs with the project's package manager, for example `pnpm add -E @delali/sirannon-db better-sqlite3`.
- Ask you to install uWebSockets.js from its GitHub repository when you choose to serve the database, because its author publishes it only on GitHub.
- Ask you to approve the build script of `better-sqlite3` when pnpm 11 refuses to run it.
- Read the documentation for the installed version at sirannon.sondelali.com.
- Type-check and run the code that it writes, so that it can confirm that a row it writes comes back from a read.

Claude Code asks you before Claude runs each command, unless your permission settings already allow that command.

## Source and support

Every day, a workflow in [assetcorp/agent-skills](https://github.com/assetcorp/agent-skills) copies the skill into this plugin from the [Sirannon repository](https://github.com/assetcorp/sirannon-db/tree/main/skills/sirannon), which holds its source. Other agents can install the same skill with `npx skills add assetcorp/sirannon-db`. Report a problem in the [Sirannon issue tracker](https://github.com/assetcorp/sirannon-db/issues).

## License

The Apache License, Version 2.0, covers this plugin. The workflow copies the LICENSE and NOTICE files in this folder from the Sirannon repository along with the skill.
