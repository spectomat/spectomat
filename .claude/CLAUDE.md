# CLAUDE.md

An agentic ledger, transient by nature. Durable knowledge lives in the files below: read it there, write it there, and keep only pointers and unsettled notes here.

## Where the knowledge lives

| Need | Read |
| --- | --- |
| Layout, the directory policy, verifying a change (always `npm run gates`), installing, conventions, commits | `CONTRIBUTING.md` |
| The normative design: Constitution, floor, phases, ledger, blocked — read before changing behaviour | `plugin/references/contract.md` |
| The loop: setup, pick, dispatch, progress check | `plugin/skills/run/SKILL.md` |
| The terms — flow, iteration, phase, task, floor, contract, slug. Use these words, not synonyms | `plugin/references/glossary.md` |
| Phase procedures: gates, memorize, log format | `plugin/references/` |
| The user guide | `plugin/docs/guide.md` |
| Third-party material and licences | `plugin/NOTICE.md` |

## Ledger

Rules learned from the operator's edits, newest first. Once a rule settles, move it to its durable home above and delete it here.

- Adding a file outside `plugin/` → ask first; the repo holds only the plugin, `scripts/verify_all.sh`, the logo and the root docs → the operator deleted CI, GitHub templates, `docs/` (decisions included) and `data/` after 0.14 (2026-11-28).
