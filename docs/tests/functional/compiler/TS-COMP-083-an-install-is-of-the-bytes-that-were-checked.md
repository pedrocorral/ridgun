---
id: TS-COMP-083
title: A compiler is installed only when every check asked for ran on its very bytes
level: functional
covers: [FR-COMP-047]
status: automated
automated_in:
  - tests/runtime/run-install-record.sh
---
# TS-COMP-083 — An install is of the bytes that were checked

FR-COMP-047 asks that no figure of a version is worse than the version before (point 13), and that the
gate measures it (AC-9). Both are said of a binary. 1.1.68.188 was installed with eleven checks that had
run on an earlier build of it (FINDINGS E983). `tests/checked.sh` writes down the bytes a check ran on,
its status and each line that fails; `tests/may-install.sh` reads that record before an install.

## Preconditions / fixtures
- `tests/installed/1.1.68.188.txt`, the record of that version written from the log of the day, and what was asked of it.
- No compiler is run: two small files stand for the two binaries.

## What is checked
| Aspect | What it asks |
|---|---|
| result | with every check held on the same bytes the install is let through; of a check that ran twice the last counts |
| errors | it is refused when a check ran on other bytes, never ran, did not come to its end, was cut off after a known line, ended with 1 and said no line that fails, or said one under a status of 0; so is a list that asks for nothing |
| neighbours | a line known to fail, with its row, is let through and said before all else; it lets no other line through beside it, and a row that is not in FINDINGS is refused |
| context | the record of 1.1.68.188 is refused, with its eleven checks named |
| context, errors | each group the table of tests/before-install.txt gives for the files a version changes is asked, or left with its reason; one that is neither, or left with none, refuses the install (FINDINGS E1014) |
| result | a check keeps its own status, its whole output, and each line that fails |
| errors | a binary that changes while it is checked, or is not there, fails the check |
| context, errors | the name of a group is written only for its own script run whole: with an argument, with a word that makes it run a part, or with another script, nothing is run nor written (FINDINGS E1094) |
| speed, context | a run of a group that compares times (`# @clocked`) counts, green or red, only when other programs used no more than half of a processor while it lasted; one with a neighbour is void and run again, one that is red on a quiet machine is red, and a group that never has the machine fails (FINDINGS E1099, ASSUMPTIONS A231); the gate asks these groups last, each once (A233) |
| errors | a check that failed and does not say, by its last line, how many lines it ran and how many failed did not come to its end; counts that are not those of its lines are not taken |
