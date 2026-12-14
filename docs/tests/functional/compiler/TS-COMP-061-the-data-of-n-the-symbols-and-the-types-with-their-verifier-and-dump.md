---
id: TS-COMP-061
title: The data of stages 3 and 4 — N, the table of symbols and the types — with the verifier and the dump of N, in time and memory that grow as the tree
level: functional
covers: [FR-COMP-047]
status: automated
automated_in:
  - src/test/ridgun/test core.ridgun
  - tests/runtime/run-core.sh
---
# TS-COMP-061 — N, the symbols and the types, with the verifier and the dump of N

Step 2a of `docs/compiler/design/08-migration.md` (TASK-0186): the data of 03 §2, §3 and §5 as types
of their own files (`front/meaning/types`, `symbols`, `core`), the verifier of N (04, end of stage 4,
`front/meaning/verify`) and its dump (01 §7 T1, `front/meaning/dump`). Nothing of the build reads
them yet: they are given values made by hand.

## Preconditions / fixtures
- `bin/ridgunc`; run `sh tests/runtime/run-core.sh` from the repository root (the gate runs it as the
  group `core`).

## Steps / inputs
The unit checks give types, signatures, tables, nodes and functions written by hand, each with the
text or the faults it must give. The speed run takes a number n and verifies and dumps a function
of n lets in a chain.

## Acceptance criteria
- AC-1: a type is printed with an argument that has arguments in parentheses, a function, a tuple,
  a tensor with its dimensions, a variable, both unknowns and the error; a signature with a rest
  and one with no parameter.
- AC-2: the rows of the table are numbered from 0; a symbol prints as its template and number, and
  as its number alone when it has no row; no row is found past the table.
- AC-3: `n kids` gives the children of a match, of `||` lines, of an update and of a field set in
  the order they are evaluated; `n map kids` replaces each child and keeps the numbers.
- AC-4: a right function has no fault; a local used where no binding reaches (after its let, in
  another arm, outside its lambda), bound twice, outside the count; a symbol of no row in a call
  and in a pattern; a node number given twice and numbers that are not dense are each one fault,
  with its text; the `||` lines are joined by their data.
- AC-5: the dump of a let with a call, and of a match with a shared name and a condition, is the
  text written in the check, every node with its number and its place.
- AC-6: both targets (LLVM and the x86-64 encoder) pass the unit checks.
- AC-7: a chain of 20 000, 40 000 and 60 000 lets has no fault, its dump grows by one step, and the
  instructions and the peak memory grow as n (tests/runtime/growth.sh, FR-COMP-047 points 10–13).

## Not covered
N made from a source (08 steps 2f and 2g), and `ridgunc dump --stage 4`, which comes with them.
