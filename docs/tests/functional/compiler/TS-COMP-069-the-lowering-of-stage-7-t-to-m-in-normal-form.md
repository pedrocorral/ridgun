---
id: TS-COMP-069
title: Stage 7, the lowering — T to M in normal form, every choice one decision tree, every case that builds lowered with no fault, in time and memory near linear
level: functional
covers: [FR-COMP-001, FR-COMP-003, FR-COMP-005, FR-COMP-007, FR-COMP-034, FR-COMP-035, FR-COMP-047]
status: automated
automated_in:
  - tests/runtime/run-lowering.sh
  - tests/cases/functions/a_function_value_given_fewer_or_more_arguments_than_its_type_waits_or_goes_on.ridgun
---
# TS-COMP-069 — The lowering of stage 7

Stage 7 of `docs/compiler/design/08-migration.md`, written on os2/warp (ASSUMPTIONS A123): the
lowering of T to M (`middle/lower`, design 06 and 13). The script reads it through
`ridgunc dump --stage 7`, which prints each unit of M, then the diagnostics of the stages up to 6
and the faults the verifier of M finds.

## Preconditions / fixtures
- A compiler built from the line; run `RIDGUNC=<it> sh tests/runtime/run-lowering.sh` from the
  repository root (the gate runs it as the group `lowering`).

## Acceptance criteria
- AC-1 (result): the clauses of a function are one decision tree whose arms are joins; a guard
  that fails goes on to the line below; a call in the last place is a tail call.
- AC-2 (result): `||` lines are grouped by their data, not by the order written; a group of
  several lines is one call of the runtime given a lambda for each line (FR-COMP-001,
  FR-COMP-003); a quota is entered, its body bound, and left (FR-COMP-007).
- AC-3 (result): a lambda takes the locals it reads as its first parameters; a pattern of a `Let`
  takes the value apart before the rest; a record made again keeps the parts it reads, in the
  order of its fields with those an expansion adds (FR-COMP-005 point 2); an `idem` function has
  its wrapper (FR-COMP-035) and an `arch` function a unit for each variant (FR-COMP-034).
- AC-4 (errors): a program stage 5 refuses is said once, status 1; the lowering adds nothing.
- AC-5 (context): a `mut` local set in the arms of a choice reaches the code after it through the
  join; a call that is not the last is bound.
- AC-6 (neighbours): every case of `tests/cases` that builds gives M with no fault, but those
  `tests/runtime/declare-decided.txt` holds.
- AC-7 (speed, memory): a program of n functions, each a choice over a type of three constructors,
  n from 1 000 to 4 000: the instructions and the peak grow as n or n log n (FR-COMP-047 points 11
  to 13).

- AC-8 (result, context, targets): a function value is given exactly as many arguments as its type
  has (07, stage 9): given fewer, it is a function value of a unit that waits for the rest; given
  more, it is applied to its own and its result to the rest; a type with no parameter is given none
  (FINDINGS E309). The case of `tests/cases` gives the same values on every target the case runner
  builds, once the back end of step 5 builds from stage 7.

Not covered here: targets. M is the same for every target; stage 9 and the back end read them.
