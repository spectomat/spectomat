---
name: run
description: "Run the Spectomat code development flow"
argument-hint: "[max-iterations]  (default 100)"
allowed-tools: [Read, Grep, Glob, LS]
---

# Spectomat run

You drive the Spectomat flow in this session: set the floor up once, then run iterations until no slug is left at a working phase. Each iteration dispatches one fresh phase agent; you only pick, dispatch and report. You never do a phase's work yourself.

- `plugin_root` is the plugin's root folder, two folders above this skill's base directory, written as an absolute path that ends in `/`. The phase agents read their contract and templates from it.
- The cap is the number the user gave after the skill name, or 100 when there is none.
- The floor holds the whole state. Lost track after a compaction → read `<plugin_root>/skills/run/SKILL.md` again and continue at *2. Iterate*.
- Read `<plugin_root>/references/contract.md` *The floor* and *Phase boundaries* first: they define every path and phase used below.

## 1. Set up

Work from the root of the git repository. Each refusal is one line naming the cause, and then you stop.

1. Not a git repository → refuse: "create a git repository first; the factory commits every task".
2. Create `.wishlist/` and `.spectomat/`. Create `.spectomat/log.md` holding `# Spectomat factory log` when it is missing.
3. Render each operator file only when it is missing — never overwrite one:
   - `.spectomat/.gitignore` — the code block of `<plugin_root>/templates/gitignore.md`.
   - `.spectomat/memory.md` — `<plugin_root>/templates/memory.md`, with the repository placeholder in its title replaced by the repository root path.
   - `.spectomat/gates.sh` — the script `<plugin_root>/templates/gates.md` describes. Then make it executable.
4. Run the gates script `.spectomat/gates.sh`. A non-zero exit → refuse: "the project's gates fail; fix them first".
5. Move each `.wishlist/<slug>.md` to `.spectomat/<slug>/draft.md`. A `.spectomat/<slug>/` that already exists → refuse, naming it.
6. Stage the removals under `.wishlist/`, the operator files step 3 wrote, and `memory.md` when git does not track it yet. Something staged → commit it as `chore(spectomat): floor setup, <n> draft(s)`.
7. Dirt is not silent → refuse: "the git tree is dirty; commit or stash first".
8. For each slug at a working phase, create `feat/<slug>` from `HEAD` when it does not exist. Leave `HEAD` where it is.
9. No slug at a working phase → refuse: "nothing to do; drop a `.md` idea into `.wishlist/`".

## 2. Iterate

Repeat these steps, counting iterations from 1. Never stop between iterations to summarise, ask or wait.

1. **Pick.** Read each slug's phase off its files. Take the first slug at `IMPLEMENT`, else at `PLAN`, else at `SPECIFY`, in alphabetical order of the slug: work in progress is finished before a new draft is read. None left → *3. Finish*.
2. **Check.** Dirt is not silent → stop the flow and report the dirty paths. Never clean them yourself.
3. **Dispatch.** Launch one subagent with the Agent tool: `subagent_type` is `spectomat:` plus the phase in lower case, `run_in_background` is `false`, and the prompt is exactly these three lines:

   ```text
   phase: <PHASE>
   slug: <slug>
   plugin_root: <plugin_root>
   ```

4. **Judge progress.** The iteration made progress when the slug's phase moved on, or, at `IMPLEMENT`, when its count of pending tasks fell. No progress → write the slug's `blocked.md` as the contract's *Blocked* says, with the reason "no progress in <PHASE>", and append its log line. Never retry an iteration.
5. **Report.** Print one line: `<n>. <PHASE> <slug> — <the first line of the agent's report>`.
6. **Cap.** The count reached the cap → stop the flow and say that `/spectomat:run` resumes it.

## 3. Finish

Print at most six lines:

- each `DONE` slug with its branch `feat/<slug>`, for the operator to merge by hand,
- each `BLOCKED` slug with the reason from its `blocked.md`,
- the number of iterations run,
- a reminder to review the uncommitted changes to `.spectomat/memory.md` and commit them.
