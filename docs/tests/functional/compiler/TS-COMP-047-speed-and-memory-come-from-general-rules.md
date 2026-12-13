---
id: TS-COMP-047
title: Speed and memory come from general rules; each rule is measured at two sizes, in time and in peak memory
level: functional
covers: [FR-COMP-047]
status: planned
automated_in: []
---
# TS-COMP-047 — Speed and memory come from general rules

The cases are written with the pass that gives each rule (`docs/compiler/design/16-optimizations.md`).
Until then FR-COMP-011 and TS-COMP-011 hold the floor.

## Preconditions / fixtures
- `bin/ridgunc`; run with `./bin/ridgunc run tests/run.ridgun <group>`: each case on every back end
  of the table of targets, with a limit of time and of memory on the run.
- A case of growth runs one step `n` times at two sizes and prints both times and both peak
  memories; the harness bounds their ratios. It bounds no single time.

## Steps / inputs
One program for each row below. Each names `FR-COMP-047` and has the lines `aspect: speed, memory`.

## Expected results (map to acceptance criteria)
| AC | Case to write (`tests/cases/perf/…`) | Sizes | Bound |
|---|---|---|---|
| AC-1 | `tail_calls_between_two_functions_with_forty_arguments` | 3 000 000 rounds, each target | the memory bound of `mutual_tail_calls_3m` |
| AC-2 | `a_text_and_a_list_grow_in_place_at_every_position` (an argument of a call that is not last; inside a constructor argument; bound to a name) | 20 000 and 200 000 steps | cost per step within a factor of two; peak memory linear in the final size |
| AC-3 | `parts_of_every_type_are_taken_at_the_last_use`; `a_value_rebuilt_from_all_its_parts_is_the_same_block` (a record, a tuple, a constructor value, a list) | 1 000 and 200 000 steps | no block allocated per step after the first; the same block |
| AC-4 | `a_function_of_the_user_given_a_lambda_that_captures_calls_it_directly` | 10 000 000 rounds | within 10% of the loop written by hand |
| AC-5 | `a_parameter_read_through_a_name_is_borrowed` | 10 000 000 calls | no count of the list changes; no block left |
| AC-6 | `ridgunc lint` on the stages after the checker | — | no condition on the text of a function's name |
| AC-7 | the cases of FR-COMP-011 AC-4 and AC-7 with 12 parameters and 40 locals | as those cases | the same bounds |
| AC-8 | `a_function_of_many_statements_compiles_in_linear_time`; `a_long_list_literal_compiles_in_linear_time`; the self-build | 2 000 and 8 000 statements; 8 000 and 32 000 elements | time under five times for four times the size; self-build time and peak memory not above the installed compiler's |
| AC-9 | the gate lists, for each of points 1 to 7, a case at two sizes that names this requirement | — | none missing |
| AC-10 | `tests/cases/perf/a_million_*` and `tests/runtime/run-memory-of-texts.sh` (they exist) | as written | each inside its bound of bytes; nothing left by the cases that make and drop |
