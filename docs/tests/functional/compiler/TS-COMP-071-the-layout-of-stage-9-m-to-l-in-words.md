---
id: TS-COMP-071
title: Stage 9, layout — M to L in words, one description of every value, every case that builds laid out with no fault, near linear
level: functional
covers: [FR-COMP-002, FR-COMP-047]
status: automated
automated_in:
  - tests/runtime/run-lir.sh
  - src/test/ridgun/test laid words.ridgun
  - tests/cases/functions/a_function_that_takes_nothing_from_around_it_is_one_value.ridgun
---
# TS-COMP-071 — The layout of stage 9

Stage 9 of `docs/compiler/design/08-migration.md` (step 4), written on os2/warp (ASSUMPTIONS A123):
M as stage 8 gives it becomes L (`back/lir`, design 07 and 14 §4 to §6). The script reads it through
`ridgunc dump --stage 9`, which prints each function of L and the pool, then the diagnostics of the
stages up to 6 and the faults of the verifiers of M and of L.

## Preconditions / fixtures
- A compiler built from the line; run `RIDGUNC=<it> sh tests/runtime/run-lir.sh` from the
  repository root (the gate runs it as the group `lir`).

## Acceptance criteria
- AC-1 (result): a value of a constructor is a block of its header (kind, parts, place among the
  constructors of its type), the address of the text of its name and its parts; a constructor with
  no part is a block of the pool; a truth value is its word; an `Int` outside 63 bits is a number of
  the pool (ASSUMPTIONS A139).
- AC-2 (result): a choice on the constructor of a block reads its header once and compares the place;
  the last case of a choice with nothing for the rest has no test (FINDINGS E313).
- AC-3 (result): a sum and a product of two `Int`s are written in place with the test that keeps
  them in 63 bits, and call the entry of their row otherwise (ASSUMPTIONS A142).
- AC-4 (result): a function that calls itself last sets the parameters it changes and starts its
  `repeat` again; a join is a block its jumps leave.
- AC-5 (result): a function value is a block of its header, the address of the second entry of its
  function and what it took; applying it loads that address and calls it with the value first; the
  second entry reads what the value took and calls the function last (16 R8, ASSUMPTIONS A143). A value
  that took nothing is one block of the pool, as a constructor with no part is (FINDINGS E679).
- AC-6 (result): a row of the registry whose last parameter takes the rest takes its operands as one
  tuple, freed after the call (ASSUMPTIONS A141).
- AC-7 (errors): a program stage 5 refuses is said once, status 1; layout adds nothing.
- AC-8 (context): a word read before any test of a `repeat`, from a parameter the `repeat` does not
  set, stands before it (`read once`, 16 R14); a part read under a test stays (ASSUMPTIONS A140); a
  parameter passed unchanged to the call of itself is not set again (FINDINGS E316).
- AC-9 (neighbours): every case of `tests/cases` that builds goes through stage 9 with no fault of the
  verifiers of M or of L, but those `tests/runtime/declare-decided.txt` holds.
- AC-10 (speed, memory): a program of n functions, each a choice over a type of three constructors,
  n from 1 000 to 4 000: the instructions and the peak grow as n or n log n (FR-COMP-047 points 11
  to 13; FINDINGS E317).
- AC-11 (result, memory): the slots of a function are shared by their live ranges, the parameters in
  their places, so its frame is computed (07): `total` of the test program, 22 variables and
  temporaries, has a frame of fewer than 10 slots.

Not covered here: targets (L is the same for every target; stage 10 reads it, step 5); the run of
what layout gives, until the back end of step 5 builds from it (the cases of `tests/cases` then
check it), and with it a slot shared by two values live at once (the verifier of L checks that a slot is set before it is read, not that it keeps its value); the entries of the runtime as the runtime of step 5 exports them; a load moved from under
a test (FINDINGS E315).
