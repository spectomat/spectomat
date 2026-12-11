# Glossary

## Plugin

- **Plugin** is Spectomat itself: a Claude Code plugin made of skills, agents, templates and reference files — Markdown only.

- **Command** is a slash command the user types, each one a skill: `/spectomat:run`, `/spectomat:status`, `/spectomat:help`.

- **Session** is the Claude Code session where `/spectomat:run` was called. It runs the flow: it picks each iteration's phase and dispatches the agent for it.

## Work

- **Flow** is one unattended run that turns drafts into committed code: the sequence of iterations from `/spectomat:run` until no slug is left at a working phase, or the cap.

- **Iteration** is one step of the flow: one phase on one slug, and at most one commit.

- **Phase** is one kind of work on a slug: `SPECIFY`, `PLAN`, `IMPLEMENT`. It is read off the slug's files, where `DONE` and `BLOCKED` are the two terminal values.

- **Slug** is the name of one idea: the draft's file name without `.md`, and the directory `.spectomat/<slug>/` that holds all files of that idea.

- **Draft** is the idea as the user wrote it: `<slug>/draft.md`.

- **Spec** is the normative description of what to build, made from the draft: `<slug>/spec.md`.

- **Plan** is the split of a spec into tasks: an overview and one task file per task.

- **Task** is one independent piece of work in a plan, with its own file, tests and commit.

- **Task ledger** is `<slug>/tasks.json`: the list of the slug's tasks with their dependencies, status and closing evidence.

- **Blocked** is a slug a phase could not finish: its `blocked.md` holds the reason, and it leaves the flow until the operator deletes that file.

- **Verification gate** is one command in `.spectomat/gates.sh` that must exit 0 for work to count as passing.

## Floor

- **Floor** is `.spectomat/`: the directory the flow keeps in the user's project. Its files are the flow's whole state.

- **Contract** is the plugin's `references/contract.md`: the rules that bind every phase. The operator amends it in the Rules of `.spectomat/memory.md`, which win over it.

- **Memory** is `.spectomat/memory.md`, tracked and committed by the operator only: first the operator's **Rules**, which win over the contract and every brief and which no phase writes; then durable facts about the user's codebase — map, commands, patterns, traps.

- **Marker** is `<slug>/done.md` or `<slug>/blocked.md`: the record, on the floor, of how a slug finished.

## Machinery

- **Brief** is an agent's instruction file under `agents/`.

- **Phase agent** is the fresh subagent that performs one phase: `spectomat:specify`, `spectomat:plan`, `spectomat:implement`.

- **Task agent** is `spectomat:task`: the fresh subagent that builds and gates one task, dispatched by `spectomat:implement`.
