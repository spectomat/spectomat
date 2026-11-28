# Log Format

`.spectomat/log.md` is append-only: add one line at its end and never edit an earlier one. Each phase writes exactly one line, just before its last write (the contract's *Phase boundaries*):

```text
- <date -u +%FT%RZ> · <PHASE> · <slug> · <message>
```

Take the timestamp from `date -u +%FT%RZ`, never from memory. No commit SHA in the message: `git log` is the ledger of commits, this file the ledger of phases.

The message is numbers, never adjectives — `Task 2/6 done · tests 41/41`, not "tests mostly passing". A log line without numbers did not run the gates. A blocked slug's message is `blocked: <reason>`.

`log.md` is on the local floor: the line enters no commit and never counts as dirt.
