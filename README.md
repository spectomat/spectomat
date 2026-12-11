# Spectomat

<img src="assets/logo.png" alt="" width="88" align="right">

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

> Requires `git` on PATH. Claude Code asks before each command the flow runs. To get fewer prompts, allow the specific commands listed in [Permissions](#permissions).

### Permissions

Spectomat pre-approves nothing beyond reading files. Claude Code asks before each command or edit a flow makes, and you approve each one as it comes up. Nothing more is needed.

To get fewer prompts, you can allow the flow's own commands in your project's `.claude/settings.json`. Each rule names one command and, where it can, one path:

```json
{
  "permissions": {
    "allow": [
      "Bash(git rev-parse *)", "Bash(git status *)", "Bash(git diff *)", "Bash(git log *)",
      "Bash(git add *)", "Bash(git commit *)", "Bash(git branch *)", "Bash(git checkout feat/*)",
      "Bash(git stash *)", "Bash(git reset *)", "Bash(git rev-list *)",
      "Bash(mkdir -p .wishlist .spectomat)", "Bash(mv .wishlist/*)", "Bash(mv .spectomat/*)", "Bash(rm .spectomat/*)",
      "Bash(chmod +x .spectomat/gates.sh)", "Bash(./.spectomat/gates.sh)",
      "Bash(date -u +%FT%RZ)", "Bash(echo *)",
      "Edit(.spectomat/**)"
    ]
  }
}
```

| Rule | Why the flow needs it |
| --- | --- |
| `git` subcommands | read the tree, commit each task on its `feat/<slug>` branch, set aside a failed task's files with `stash` and `reset` |
| `mkdir`, `mv`, `rm` | create the floor, move each draft from `.wishlist/` into its slug, drop a task file a dead iteration left |
| `chmod`, `./.spectomat/gates.sh` | make the gates script runnable, run it before each commit |
| `date`, `echo` | stamp each log line, record the gates exit code |
| `Edit(.spectomat/**)` | write specs, plans, task files and logs on the floor; it covers every file tool, and the redirect into the gates log |

The list leaves out `git push`, `git clean` and any delete outside the floor. Your source files stay behind a prompt: the task worker asks before each code edit. You can allow them per folder, such as `"Edit(src/**)"`, and the commands your `gates.sh` and tests run, such as `"Bash(npm test)"`. A run in `claude -p` mode cannot answer a prompt, so there a missing rule blocks the slug. See [permission settings](https://code.claude.com/docs/en/permissions).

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

Issues and pull requests are welcome. Read [CONTRIBUTING.md](CONTRIBUTING.md) first.

This project ships a [Code of Conduct](CODE_OF_CONDUCT.md). Security reports go through a [private advisory](https://github.com/spectomat/spectomat/security/advisories/new), never a public issue.

## Licence

MIT, see [`LICENSE`](plugin/LICENSE). Copyright © 2026 Alex Litskevich.

Third-party material and its licences are listed in [`NOTICE.md`](plugin/NOTICE.md).
