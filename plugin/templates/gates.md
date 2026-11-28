# `.spectomat/gates.sh`

`/spectomat:run` writes the code block below to `.spectomat/gates.sh` once, when it is missing, and makes it executable. `{{REPO}}` is the repository root. `{{GATES}}` is compiled from the scripts of the repository's `package.json`:

- a `gates` script → the one line `npm run gates`;
- otherwise one line per `typecheck`, `lint` and `test` script it defines, in that order — `npm test` for `test`, `npm run <script>` for the others;
- none of them, or no `package.json` → these lines, so a repository with no gates yet passes:

  ```bash
  # No gates detected. Add this repo's gates below, one per line:
  #   npm run typecheck
  #   npm run lint
  #   npm test

  echo "ok: no gates yet — add them above"
  ```

```bash
#!/bin/bash
# Spectomat verification gates for {{REPO}}.
#
# The single gate command of this project. Run from the repository root, once
# per task in the IMPLEMENT phase before that task's commit. Exit 0 means every
# gate passed.
#
# This file was generated once, from the scripts package.json defined at the
# time. It is yours to edit: add, remove or reorder the lines below. `set -e`
# stops at the first failure, so the exit code always means what it says.
# Never weaken a gate to make an iteration pass.

set -e
cd "$(dirname "${BASH_SOURCE[0]}")/.."

{{GATES}}
```
