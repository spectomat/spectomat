# Contributing

Thank you for taking an interest. Spectomat is a Claude Code plugin, not an application: Markdown skills, agent briefs, templates and reference files. There are no scripts, no dependencies and no build.

## Layout

| Path | What it is |
| --- | --- |
| [`plugin/`](plugin/) | The plugin itself — the only folder that ships, and the folder submitted to the plugin directory. Markdown, text, JSON and images only. |
| [`.claude-plugin/marketplace.json`](.claude-plugin/marketplace.json) | This repository as a one-plugin marketplace, source `./plugin`. |
| [`scripts/verify_all.sh`](scripts/verify_all.sh), [`assets/`](assets/), [`.claude/CLAUDE.md`](.claude/CLAUDE.md) | Dev tooling, the logo and the agent ledger — never shipped. |

## Before you start

Read these in order. They are short, and they carry the vocabulary the rest of the repo assumes.

| File | What it is |
| --- | --- |
| [`plugin/references/glossary.md`](plugin/references/glossary.md) | The terms — flow, iteration, phase, task, floor, contract, slug. Use these words, not synonyms. |
| [`plugin/docs/guide.md`](plugin/docs/guide.md) | The user guide, printed together with the glossary by `/spectomat:help`. |
| [`plugin/references/contract.md`](plugin/references/contract.md) | The normative design: the rules binding every phase, the floor, the phases and the ledger. |
| [`plugin/skills/run/SKILL.md`](plugin/skills/run/SKILL.md) | The loop: setup, the pick, the dispatch, the progress check. |

## The directory policy

The plugin directory accepts, from an unverified publisher, only Markdown, text, JSON, YAML and images under `plugin/`: no hooks, no scripts, no inline shell in a skill, and no pre-approved tool in `allowed-tools` beyond `Read`, `Grep`, `Glob` and `LS`. Its word check also refuses, in any file under `plugin/`: shell commands in a ` ```bash ` block, package manager names, variables such as `${CLAUDE_PLUGIN_ROOT}`, `$ARGUMENTS` or, in a skill, a `{{NAME}}` placeholder, settings-file names, web addresses, character codes, code that looks like an address such as `window.top`, and any link but a plain inline Markdown link with no space in its target. Write a step that needs a shell as a plain-words instruction to Claude; a skill finds the plugin root from its own base directory and reads its arguments as given. Install steps, permissions and links belong in the top-level README. `scripts/verify_all.sh` checks these rules.

## Verifying a change

Run one command from the repository root. It is the only way to verify a change.

```bash
npm run gates
```

It runs `scripts/verify_all.sh`: four checks in parallel, one line each, then the output of any that failed:

- `claude plugin validate --strict` on the plugin and marketplace manifests,
- the directory policy on `plugin/`,
- every relative markdown link across the docs,
- `git diff --check`.

What the checks cannot cover is the live runtime. **Exercise a real flow in a scratch git repository, never in this checkout.** A phase agent is confined to the project under flow; one that reaches into this repository is a bug in the contract.

```bash
claude -p --plugin-dir <this repo>/plugin \
  --allowedTools "Bash(git rev-parse *)" "Bash(git status *)" "Bash(git diff *)" "Bash(git log *)" \
  "Bash(git add *)" "Bash(git commit *)" "Bash(git branch *)" "Bash(git checkout feat/*)" \
  "Bash(git stash *)" "Bash(git reset *)" "Bash(git rev-list *)" \
  "Bash(mkdir -p .wishlist .spectomat)" "Bash(mv .wishlist/*)" "Bash(mv .spectomat/*)" "Bash(rm .spectomat/*)" \
  "Bash(chmod +x .spectomat/gates.sh)" "Bash(./.spectomat/gates.sh)" "Bash(date -u +%FT%RZ)" "Bash(echo *)" \
  "Edit(.spectomat/**)" "Edit(src/**)" "Edit(test/**)" \
  "Bash(npm test)" \
  -- "/spectomat:run 5"
```

A headless run approves nothing by itself: pass the README's *Permissions* allow list, plus the scratch repo's source folders and test commands, or every phase blocks. A change to a brief, the contract or that allow list is not verified until such a run reaches `DONE` — static gates cannot see a permission gap or a brief that contradicts the contract.

## Testing the installed plugin

The installed plugin is a cache copy under `~/.claude/plugins/cache/spectomat/`. Edits here are not live until the version in `plugin/.claude-plugin/plugin.json` is bumped and the plugin reinstalled. Restart Claude Code after an install or update — a live session keeps the old copy. Run from the repository root:

```bash
claude plugin marketplace add .
claude plugin install spectomat@spectomat
claude plugin update spectomat@spectomat
```

## Conventions

These are enforced by review, not by a linter.

- Markdown paragraphs and list items are one line each, no hard wraps. Fenced blocks, tables and frontmatter are the only multi-line structures.
- Plain English, B2 or above. Neutral tone, no rare words.
- Prefer formal definitions over prose, and structured content — sections, lists, tables — over paragraphs.
- Placeholders in templates are `{{...}}`, replaced literally by the step of `plugin/skills/run/SKILL.md` that renders the template. A new placeholder needs a value there.
- Phases are upper case (`SPECIFY`, `PLAN`, `IMPLEMENT`). Agent types and brief files are lower case (`spectomat:plan`, `plugin/agents/plan.md`).
- A rule that binds every phase belongs in `plugin/references/contract.md`'s Constitution and nowhere else. A brief's Rules list holds only what is true of that one phase. A rule that would read the same in two briefs is a contract rule: move it rather than repeating it.
- A change to what a phase does belongs in its brief, not in the contract or the loop.
- Use `${CLAUDE_PLUGIN_ROOT}` only as a path prefix, always followed by `/`.
- `CLAUDE.md` is a transient ledger that only points at the docs: durable knowledge never lives there.

## Commits and pull requests

- Conventional commits: `feat:`, `fix:`, `refactor:`, `docs:`, `style:`, `test:`, `chore:`. A scope is welcome — `feat(flow): …`.
- One concern per pull request.
- State a failing check plainly in the pull request. It is more useful than a silent pass.

## Third-party material

Material taken from another project goes in `plugin/NOTICE.md` with its licence, and the licence text goes beside it as `plugin/LICENSE-<project>.txt`. List the derived files there too.

## Licence

By contributing you agree that your contribution is licensed under the MIT License, as in [`plugin/LICENSE`](plugin/LICENSE).
