# Security policy

## Supported versions

The `main` branch holds every security fix. Before you report a problem, install the skill again with `npx skills add`, or update its plugin with `claude plugin update <name>@assetcorp`, in case a fix already exists.

## Where to report

Report a security problem through a private advisory form, which keeps the report private until a fix is released:

- When the skill comes from a product repository, use the advisory form of that repository, so that the fix reaches the product's skill and this repository together. The README's table of skills from product repositories links each one, and the form is on the repository's **Security** tab under **Report a vulnerability**.
- For any other skill, the plugin marketplace, a plugin manifest, or the sync and validation workflows, use [this repository's advisory form](https://github.com/assetcorp/agent-skills/security/advisories/new).

Keep the problem out of public issues and discussions until a fix is released.

Include as much as you can:

- The skill, whether you installed it with `npx skills` or as a Claude Code plugin, and the plugin version if you use one.
- The agent that you use, with its version.
- The steps to reproduce, and a proof of concept if you have one.
- The impact that you expect, such as a command that the agent can run without asking or a secret that can leave the project.

## What to expect

I will acknowledge your report. Once I confirm the problem, I will release a fix and agree a disclosure date with you.
