# Narsil plugin for Claude Code

This plugin gives Claude a skill for adding search to an app with [Narsil](https://narsil.sondelali.com). Narsil is an open source distributed search engine, whose cluster partitions each index across its nodes and copies every write to the index's in-sync replicas. The same engine also embeds in a TypeScript, Rust, Python, or Go program, and its server lets an app in any language search over HTTP.

## What the skill covers

Claude can load the skill when you ask for search, a search bar, autocomplete, faceted filtering, or semantic search in an app, and when your project already depends on a Narsil package. The skill explains how to choose between an engine embedded in the app and a shared server. It also holds reference pages on keyword search with typo tolerance, filters and facet counts, sorting and pagination, vector and hybrid search, answers that cite their sources, offline search in a browser, persistence and snapshots, and the multi-node cluster.

## Install

In Claude Code, add this marketplace and install the plugin:

```text
/plugin marketplace add assetcorp/agent-skills
/plugin install narsil@assetcorp
```

## What the plugin runs and fetches

The plugin holds one skill written as Markdown files. It has no hooks, MCP servers, or scripts, so it sends no data anywhere when Claude loads it.

When Claude follows the skill in your project, it can take these steps:

- Install the Narsil package for your language with the project's package manager, for example `pnpm add -E @delali/narsil`, `cargo add delali-narsil`, `pip install delali-narsil`, or `go get github.com/assetcorp/narsil/packages/go/engine`.
- Ask you to install uWebSockets.js from its GitHub repository when you choose the TypeScript server, because its author publishes it only on GitHub.
- Read the documentation for the installed version at narsil.sondelali.com, docs.rs, PyPI, or pkg.go.dev.
- Start the `ghcr.io/assetcorp/narsil` container image with Docker when you choose to serve the index.
- Type-check, compile, and run the code that it writes, so that it can confirm that a document comes back from a matching search.

Claude Code asks you before Claude runs each command, unless your permission settings already allow that command.

## Source and support

Every day, a workflow in [assetcorp/agent-skills](https://github.com/assetcorp/agent-skills) copies the skill into this plugin from the [Narsil repository](https://github.com/assetcorp/narsil/tree/main/skills/narsil), which holds its source. Other agents can install the same skill with `npx skills add assetcorp/narsil`. Report a problem in the [Narsil issue tracker](https://github.com/assetcorp/narsil/issues).

## License

The Apache License, Version 2.0, covers this plugin. The workflow copies the LICENSE and NOTICE files in this folder from the Narsil repository along with the skill.
