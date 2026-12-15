# Security policy

## Supported versions

Security fixes go into the latest version of each skill on the `main` branch. Install the skill again with `npx skills add`, or update its Claude Code plugin with `claude plugin update <name>@assetcorp`, before you report a problem, in case a fix already exists.

## Where to report

The narsil, sirannon, and uhttp skills are copies of the skills in their product repositories, and the daily sync copies every fix from there. Report a problem in what one of those skills tells an agent to do to the repository that owns it, so that the fix reaches this repository and the product's own skill together:

- Narsil: [the advisory form for assetcorp/narsil](https://github.com/assetcorp/narsil/security/advisories/new)
- Sirannon: [the advisory form for assetcorp/sirannon-db](https://github.com/assetcorp/sirannon-db/security/advisories/new)
- uhttp: [the advisory form for assetcorp/uhttp](https://github.com/assetcorp/uhttp/security/advisories/new)

Report a problem in any other skill, the plugin marketplace, a plugin manifest, or the sync and validation workflows to this repository through [its advisory form](https://github.com/assetcorp/agent-skills/security/advisories/new). Each form keeps the report private until a fix is ready.

Please do not open a public issue for a security problem, and please do not disclose it publicly before a fix is released.

Include as much as you can:

- The skill, whether you installed it with `npx skills` or as a Claude Code plugin, and the plugin version if you use one.
- The agent that you use, with its version.
- The steps to reproduce, and a proof of concept if you have one.
- The impact that you expect, such as a command that the agent can run without asking or a secret that can leave the project.

## What to expect

You will get an acknowledgement of your report. Once the problem is confirmed, a fix and a coordinated disclosure will follow.
