# User guide

## Commands

| Command | Does |
| --- | --- |
| `/spectomat:run [n]` | prepares the floor, moves the wishes it finds onto it, then runs up to `n` iterations (default 100) in this session; refuses on a dirty tree |
| `/spectomat:status` | shows each slug's phase and task counts, blocked reasons, the next pick and the log tail |
| `/spectomat:help` | shows this guide |

Press `Esc` to stop a running flow. The floor keeps every result, so `/spectomat:run` resumes where it stopped.

## Install

Requires `git` on PATH.

```bash
claude plugin marketplace add spectomat/spectomat
claude plugin install spectomat@spectomat
```

## Permissions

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

## The Floor

```text
.wishlist/    the inbox: ideas, one .md each; the file name is the slug. `run` moves each into its own slug dir
.spectomat/   local: git tracks only .gitignore, gates.sh and memory.md
  <slug>/     everything of one idea, for its whole life — nothing is moved when it finishes
    draft.md    the idea as you wrote it
    spec.md     written by SPECIFY from the draft; or put a finished spec here yourself
    plan.md     the overview PLAN writes
    tasks/      task-NN-<name>.md per task, each a self-contained brief; snippets/ holds the code their steps name
    tasks.json  the task ledger: each task's status, dependsOn and closing commits
    ruling.md   decisions and defects that bind one task
    done.md     written by IMPLEMENT when the last task closes
    blocked.md  written instead, with the reason, when a phase fails
    work/       scratch: per-task gate logs, drafts, diffs
  log.md      one line per phase
  gates.sh    the project's single gate command — generated once, yours to edit, committed
  memory.md   your Rules over the contract, then durable facts the Flow learns about the codebase — tracked; you commit it
```

## The Flow

The flow is a sequence of iterations run by the session you called `/spectomat:run` in. Each iteration reads every slug's phase off its files, picks one, and dispatches a fresh phase agent for it.

```text
<slug>/draft.md ──SPECIFY──▶ spec.md ──PLAN──▶ plan.md + tasks/ + tasks.json ──IMPLEMENT×n──▶ done.md
                                                                     (one task agent each: TDD, gates, one commit)
```

Work in progress is finished before a new draft is read: `IMPLEMENT` outranks `PLAN`, which outranks `SPECIFY`. Drafts are read in alphabetical order of the file name, so the name is how you fix the order they are worked in.

> It is dark! Nobody is asked anything. Every open choice becomes an `assumed` row in the spec's Decisions table. A phase that fails, or an iteration that makes no progress, writes `.spectomat/<slug>/blocked.md` with the reason, which takes the slug out of the flow. Fix the cause, delete `blocked.md`, and run again.

`memory.md` and `gates.sh` are rendered from the plugin templates at the first run. Later runs never overwrite them, so edit them in the project to change the rules, the gates or what the Flow believes about the codebase.

## Operating it

- **Feed it.** Drop a `.md` idea into `.wishlist/`. `run` moves each draft into its own `.spectomat/<slug>/draft.md`, leaving `.wishlist/` empty. A finished spec can go straight into `.spectomat/<slug>/spec.md`; the Flow then starts at planning it.
- **Steer it.** Edit a spec or a plan between runs. Write your own rules in the `## Rules` section of `.spectomat/memory.md` — they win over the contract and every brief, and the Flow never edits them. Edit the rest of `memory.md` to correct what the Flow believes about the codebase.
- **Read what it learned.** `memory.md` is the map, commands, patterns and traps every iteration reads before working and adds to before it ends — one copy, shared by every `feat/<slug>` branch. It is tracked, but the Flow never commits it: review `git diff .spectomat/memory.md` and commit what you keep.
- **Gate it.** The gates are always `./.spectomat/gates.sh`, run once per task before its commit. The first `run` writes that script from your `package.json`: a `gates` script, if present, is the single gate; otherwise every `typecheck`, `lint` and `test` script found, one line each in that order. Nothing detected? You get the script anyway, with commented examples and an honest no-op. `set -e` stops at the first failure, so its exit code is the whole run's. An iteration may never weaken a gate to pass.
- **Merge it.** Each slug's code is committed on its own `feat/<slug>` branch, one `feat` commit per task. Merge the finished branches by hand.
- **Keep the floor.** Specs, plans, ledgers and markers live in your working tree alone. ⚠️ A fresh clone does not have them and `git clean -fdx` deletes them: back `.spectomat/` up if you want them kept.
- **Start clean.** `run` refuses while anything outside the floor, `memory.md` aside, is uncommitted. Commit or stash first.
