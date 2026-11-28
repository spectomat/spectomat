# `.spectomat/.gitignore`

`/spectomat:run` writes the code block below to `.spectomat/.gitignore` once, when it is missing.

```gitignore
# Spectomat floor: only the operator's files are tracked; the rest stays local.
#
# Written once by /spectomat:run. Specs, plans, ledgers and the log live in this
# working tree only, shared by every feat/<slug> branch. memory.md is tracked,
# but the flow never commits it: its edits are yours to review and commit.
*
!.gitignore
!memory.md
!gates.sh
```
