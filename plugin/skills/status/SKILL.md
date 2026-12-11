---
name: status
disable-model-invocation: true
description: "Show factory progress: each slug's phase, task counts, blocked reasons, the next pick and the log tail"
allowed-tools: [Read, Grep, Glob, LS]
---

# Spectomat status

Report the Spectomat floor of this project. Read only: change nothing, run nothing.

1. `.spectomat/` is missing → say "Spectomat has not run here; `/spectomat:run` starts it" and stop.
2. The plugin root is two folders above this skill's base directory. Read `<plugin_root>/references/contract.md` *Phase boundaries*. Then, for each directory under `.spectomat/` holding a `draft.md`, `spec.md` or `tasks.json`, read its phase off its files.
3. Print a table, one row per slug in alphabetical order: slug, phase, and at `IMPLEMENT` or `DONE` the tasks `done/total` from its `tasks.json`.
4. For each `BLOCKED` slug, print its `blocked.md` reason.
5. Print the next pick: the first slug at `IMPLEMENT`, else `PLAN`, else `SPECIFY`, alphabetically — or "nothing to do".
6. Print the last 10 lines of `.spectomat/log.md`, and the number of `.md` files waiting in `.wishlist/`.
