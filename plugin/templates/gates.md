# `.spectomat/gates.sh`

`/spectomat:run` writes this script once, when it is missing, and makes it executable. It is the project's single gate command: every phase runs it from the repository root, once per task, before that task's commit. Exit 0 means every gate passed.

Write a bash script, in this order:

1. The bash shebang line.
2. A comment block, with the repository root path in its first line:

   ```text
   Spectomat verification gates for <the repository root>.

   The single gate command of this project. Run from the repository root, once
   per task in the IMPLEMENT phase before that task's commit. Exit 0 means every
   gate passed.

   This file was generated once, from the scripts the package manifest defined
   at the time. It is yours to edit: add, remove or reorder the gate lines. The
   script stops at the first failure, so the exit code always means what it says.
   Never weaken a gate to make an iteration pass.
   ```

3. The line that makes the script stop at the first failing command.
4. A line that changes to the repository root, found from the script's own location: the parent of the folder it sits in.
5. The gate lines, one command each, taken from the scripts of the repository's package manifest and run through the package manager its lockfile names:
   - a `gates` script → that script alone;
   - otherwise one line per `typecheck`, `lint` and `test` script it defines, in that order;
   - none of them, or no manifest → a comment that says no gates were found and lists those three as examples to add, then a line that prints `ok: no gates yet — add them above`, so a repository with no gates yet passes.
