---
id: TS-COMP-067
title: Stage 5, the types — every function typed, or what is wrong said once at its place, in time and memory near linear
level: functional
covers: [FR-COMP-020, FR-COMP-034, FR-COMP-042, FR-COMP-047]
status: automated
automated_in:
  - tests/runtime/run-types.sh
---
# TS-COMP-067 — The types of stage 5

Step 3 of `docs/compiler/design/08-migration.md`, written on os2/warp (ASSUMPTIONS A123, A124): the
equations of every function, solved (`front/check`), give T. The script reads T through
`ridgunc dump --stage 5`.

## Preconditions / fixtures
- A compiler built from the line; run `RIDGUNC=<it> sh tests/runtime/run-types.sh` from the
  repository root (the gate runs it as the group `types`).

## Acceptance criteria
- AC-1 (result): the T of each small program equals its golden line, function by function: a list
  bound to a name; a quota of bytes whose value is of a type of `Ok` and `QuotaExceeded` (A127);
  types written alone in a signature (A128); a row of a table read with one index, and clauses
  chosen by rank; an `Int` given where a type that embeds it is asked, with its `inject`; a lambda
  of no parameter called by `()`; the elements of a tensor of texts and of bytes listed, the bytes
  as `Int` (A129).
- AC-2 (errors): each said once, with status 1: an operator with no declaration for its operands;
  more indices than dimensions; a variable of the signature where no declaration takes it, named by
  its letter, the sum around it silent (FINDINGS E276); a text of two characters where a `Char` is
  wanted, while one of one character fills it (A130).
- AC-3 (neighbours): every case of `tests/cases` that builds gives no diagnostic at stage 5, but
  those `tests/runtime/declare-decided.txt` holds.
- AC-4 (speed, memory): a list literal of n numbers, a function of n clauses each matching a number, a
  chain of n values, a sum of n tensors read at a letter, and a chain of n values whose shape is
  lost at the first; n doubled twice: the instructions and the peak grow as n or n log n
  (FINDINGS E272, E570, E710; FR-COMP-047 points 11 to 13).
- AC-5 (memory): 12 800 sums of a name and a number hold, at the peak, less than twice what 12 800
  names do: what an operator offers is written when it is read, not once for each place from the
  start (FINDINGS E667). The growth of AC-4 does not see it: thirty signatures for each sum grow as n.

Not covered here: context and targets. Stage 5 reads no target; the stages after it and the build
are covered by their own suites.
