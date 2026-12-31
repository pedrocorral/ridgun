---
id: TS-COMP-070
title: Stage 8, the optimiser — M to M, calls opened, copies for known functions, entries and rounds, every holder counted once, near linear
level: functional
covers: [FR-COMP-002, FR-COMP-036, FR-COMP-047]
status: automated
automated_in:
  - tests/cases/perf/a_value_given_on_through_many_choices_is_not_made.ridgun
  - tests/runtime/run-optimise.sh
  - tests/cases/functions/a_function_given_a_function_value_gives_what_the_value_gives.ridgun
  - tests/cases/adts/a_value_made_from_the_parts_of_one_at_its_last_use_gives_the_new_value.ridgun
  - tests/cases/types/a_value_a_call_may_give_back_keeps_its_block_while_it_is_read.ridgun
  - tests/cases/functions/a_block_that_is_always_its_own_is_let_go_by_its_only_owner.ridgun
  - tests/cases/functions/a_value_one_way_keeps_and_the_code_after_writes_again_is_two_values.ridgun
  - tests/cases/functions/a_value_with_no_parts_let_go_by_its_only_owner_stays.ridgun
  - tests/cases/functions/a_value_written_into_a_text_is_let_go_by_its_one_owner.ridgun
---
# TS-COMP-070 — The optimiser of stage 8

Stage 8 of `docs/compiler/design/08-migration.md`, written on os2/warp (ASSUMPTIONS A123): M to M
(`middle/opt`, design 06, 13 and 16). The script reads it through `ridgunc dump --stage 8`, which
prints each function of M as stage 8 gives it, then the diagnostics of the stages up to 6 and the
faults of the two verifiers of M: the form of M, and the holders of every value on every path.

## Preconditions / fixtures
- A compiler built from the line; run `RIDGUNC=<it> sh tests/runtime/run-optimise.sh` from the
  repository root (the gate runs it as the group `optimise`).

## Acceptance criteria
- AC-1 (result): a small call that is in no cycle is opened; a choice on a value built in view is its
  arm and a part of it the atom it was built with (16 R6, OPT-001).
- AC-2 (result): a function given a function value built in view gets one copy for it, with what
  the value took from around it as parameters; the copy applies nothing; the original and the
  lambda are gone when nothing else reaches them (16 R7).
- AC-3 (result): a call whose value is given back at once is the last act (16 R1).
- AC-4 (result): a function that calls itself last and makes a counted state anew is an entry and a
  round (16 R12, FR-COMP-036).
- AC-5 (result): a part kept gets one more holder; a value is let go after its last use; a value
  at its last use gives its parts and its block to the value of its size made next; the build marks
  `sole` what it knows has one holder (06 `own`, 16 R4, R13, FR-COMP-002).
- AC-6 (errors): a program stage 5 refuses is said once, status 1; stage 8 adds nothing.
- AC-7 (context): a function that hands itself a new function value gets no copy for it; a function
  of words alone gets no round; a value kept after a call gets a holder before it, and the entry
  asks at run time where its round knows; a function reached only through a function value asks.
- AC-8 (neighbours): every case of `tests/cases` that builds goes through stage 8 with no fault of
  either verifier, but those `tests/runtime/declare-decided.txt` holds.
- AC-9 (speed, memory): a program of n functions, each a choice over a type of three constructors,
  n from 1 000 to 4 000: the instructions and the peak grow as n or n log n (FR-COMP-047 points 11
  to 13). So do the instructions for one long body: a list of n sums of one parameter, each alive to
  the end, n from 2 000 to 8 000 (FINDINGS E618: a table of places kept every value a place was
  ever given; E663: each way of a choice held what is read after the choice, place by place); and for n pairs built on
  two ways and taken apart after them, one after the other, n from 500 to 2 000 (FINDINGS E666).

- AC-10 (result, targets): the programs whose M stage 8 rewrites most (copies for function values,
  rounds, blocks given from one value to the next) give the same values on every target the case
  runner builds; they are cases of `tests/cases`, so once the back end of step 5 builds from stage 8
  they check what it builds.
- AC-11 (result, context): every function that calls itself has one line of what a round pays
  (`round costs`, 16): "one loop" for a counter alone and for a round that writes its value in
  place; a new block for a round that makes a counted state anew; "not its last act" for a call of
  itself that is not last; the entry of a round and a function that does not call itself have none
  (FR-COMP-047 point 14).
- AC-12 (memory, errors, neighbours): a value a row may give back, or hold in what it gives, has more than one holder after the call
  (`tests/cases/types/a_value_a_call_may_give_back_keeps_its_block_while_it_is_read.ridgun`; h13 to h18 of the unit `owning`); marked
  `sole` all the same, the verifier of the holders refuses it, a text too (l5, l7 and l8 of the unit `optimiser`); the list an item is read from
  keeps its one holder (h14, h15, l6) (FINDINGS E1039).

Not covered here: the run of what stage 8 gives on a target, until the back end of step 5 builds
from it (the cases of AC-10 then cover it); `ridgunc steps` prints `round costs` once the build
goes through stage 8 (step 5); a `Sole` the verifier of the holders refuses (a part, a borrowed
value, a value given one more holder) cannot be written from a program, since stage 8 does not
make one: the verifier runs on every function of AC-8.
