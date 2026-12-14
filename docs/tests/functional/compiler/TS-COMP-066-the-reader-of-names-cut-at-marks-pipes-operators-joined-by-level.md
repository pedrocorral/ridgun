---
id: TS-COMP-066
title: Stage 4, the reader of names — a row cut at its marks and pipes, its operators joined by their levels
level: functional
covers: [FR-COMP-014, FR-COMP-047]
status: automated
automated_in:
  - src/test/ridgun/test reader.ridgun
  - tests/runtime/run-reader.sh
---
# TS-COMP-066 — The reader of names: a row cut at its marks and pipes, its operators joined by their levels

Step 2f of `docs/compiler/design/08-migration.md` (TASK-0191), 10 §6: the leaves of stage 4 in
`front/meaning/reader`, each on written values. The build does not read them yet (08 step 2i).

## Preconditions / fixtures
- `bin/ridgunc`; run `sh tests/runtime/run-reader.sh` from the repository root (the gate runs it as
  the group `reader`).

## Acceptance criteria
- AC-1 (result): a higher level joins first, marks and word operators of one table (`a + b * c`,
  `a == 1 and b == 2`, `a + b shl c`) (e1); left-joining operators join from the left, the
  right-joining `:` from the right, also beside `+` of its level (e2).
- AC-2 (result, neighbours): an operator written before its operand takes the levels above its own
  (`not a == b`), one before another, and with no operand after it is the operator as a value (e3).
- AC-3 (errors): two operators of one level that join neither way (`a == b == c`, `a < b > c`); an
  operand missing at the end and before an operator; an operator written before its operand standing
  after one; each said at its place, with the rest of the row joined (e4).
- AC-4 (result, neighbours): a row cut at the marks of its operators; a mark that is no operator
  (`||map`) stays an item of its run; a row with no operator is one run; a group is one item (e5).
- AC-5 (result, errors): the pieces between the pipes of a row (e6); a pipe with nothing before it
  or after it is said at the pipe (e7).
- AC-6 (targets): the unit checks on LLVM and on the x86-64 encoder.
- AC-7 (speed, memory): n operands joined by `+` and `*` in turn give a tree of n operands; the
  instructions at n = 20 000, 40 000, 60 000 and the peak at n = 100 000, 200 000, 300 000 grow as n
  or n log n (growth.sh).

Not covered here: the reading of a run into segments and the word operators no reading takes
(`classify`, `best reading`), `operator callee`, `pipe form`; the build of N from the tree.
