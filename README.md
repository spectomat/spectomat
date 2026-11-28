# Spectomat

<img src="assets/logo.png" alt="" width="88" align="right">

[![CI](https://github.com/spectomat/spectomat/actions/workflows/ci.yml/badge.svg)](https://github.com/spectomat/spectomat/actions/workflows/ci.yml)
[![Licence: MIT](https://img.shields.io/badge/licence-MIT-blue.svg)](plugin/LICENSE)
[![Claude Code plugin](https://img.shields.io/badge/Claude%20Code-plugin-d97757.svg)](https://code.claude.com/docs/en/plugins)

Spec-driven code development flow for Claude Code.

You drop ideas into `.wishlist/` and call one `/spectomat:run` command, then an *unattended flow* turns each idea into a spec, each spec into a plan and tasks, and then executes all of them to produce well-tested, committed code.

## Purpose

Turn ideas into tested code with minimal manual work.

## Goals

- Automate the idea-to-code pipeline: wishlist drafts become specs, plans, tasks, committed and tested code unattended
- Package and distribute it as an installable Claude Code plugin, Markdown only
- Reach a reliable unattended flow with minimal manual intervention

## Workflow

### Install

```bash
claude plugin marketplace add spectomat/spectomat
claude plugin install spectomat@spectomat
```

> Requires `git` on PATH. To run unattended, allow the flow's commands in your settings — see [Permissions](plugin/docs/guide.md#permissions).

### Usage

Express your wish in a chat mentioning the `spectomat` keyword:

```text
use spectomat to do some marvelous things...
```

Work the wishes waiting in `.wishlist/`, for at most 25 iterations; an unfinished flow continues where it stopped:

```text
/spectomat:run 25
```

The same from the CLI, in a project with a draft on the floor:

```bash
claude -p "/spectomat:run 25"
```

Press `Esc` to stop a flow; `/spectomat:run` resumes it from the floor. Check the flow's status:

```text
/spectomat:status
```

See the full [User guide](plugin/docs/guide.md):

```text
/spectomat:help
```

### Update

```bash
claude plugin update spectomat@spectomat
```

> Restart Claude Code to apply an install or update: the plugin runs from a cache copy, so a live session keeps the old one.

## Contributing

Issues and pull requests are welcome. Read [CONTRIBUTING.md](CONTRIBUTING.md) first, and [the design decisions](docs/decisions.md), which record what was already rejected and why.

This project ships a [Code of Conduct](CODE_OF_CONDUCT.md). Security reports go through a [private advisory](https://github.com/spectomat/spectomat/security/advisories/new), never a public issue — see [SECURITY.md](SECURITY.md).

## Licence

MIT, see [`LICENSE`](plugin/LICENSE). Copyright © 2026 Alex Litskevich.

Third-party material and its licences are listed in [`NOTICE.md`](plugin/NOTICE.md).
