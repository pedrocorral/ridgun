---
id: TS-COMP-042
title: Types not written are found from their uses, in any order
level: functional
covers: [FR-COMP-042]
status: automated
automated_in:
  - tests/cases/type-inference/
  - src/test/ridgun/test infer.ridgun
  - tests/runtime/run-infer.sh
  - tests/cases/type-inference/a_scope_gives_the_last_binding_of_a_name.ridgun
  - tests/cases/tuples/places_written_from_a_result_of_another_size_do_not_build.ridgun
  - tests/cases/tuples/places_written_from_a_result_take_its_values.ridgun
---
# TS-COMP-042 — Types not written are found from their uses

## Preconditions / fixtures
- `bin/ridgunc`; run with `./bin/ridgunc run tests/run.ridgun type-inference`.

## Steps / inputs
Each case of `tests/cases/type-inference/` is one program with its expected output or build error.

## Expected results (map to acceptance criteria)
- FR-COMP-042 AC-1 → `a_generic_function_gives_the_type_of_each_call`, `the_first_of_a_list_of_texts_is_a_text`, `map_gives_a_list_of_the_results_of_its_function`, `a_lambda_inside_a_generic_function_takes_the_type_of_its_call` (1.1.24).
- FR-COMP-042 AC-2 → `a_function_parameter_called_in_an_alternative`, `the_same_branches_in_either_order_give_the_same_type`, `captured_texts_joined_inside_alternatives`, `a_lambda_on_two_unknowns_takes_texts_from_where_it_goes`, `a_local_lambda_takes_its_types_from_a_later_call`, `the_result_of_a_generic_function_is_that_of_its_lambda`.
- FR-COMP-042 AC-3 → `alternatives_inside_alternatives_give_texts`, `a_returned_function_keeps_its_types`, `a_generic_record_through_a_generic_function`.
- FR-COMP-042 AC-4 → `a_text_added_to_an_int_does_not_build`, `alternatives_given_as_a_function_with_two_types_do_not_build`, `alternatives_inside_a_lambda_with_two_types_do_not_build` (1.1.24, the message names both types).
- FR-COMP-042 AC-5 → not a case: the inventory, row by row.

## State on 1.1.23 (2026-12-08)
11 of 14 pass. Fail: `a_function_parameter_called_in_an_alternative` and `the_same_branches_in_either_order_give_the_same_type` (FINDINGS A58, RG-125), `alternatives_given_as_a_function_with_two_types_do_not_build` (it builds and prints `[one, 2]`, FINDINGS A59). The cases that pass may pass by the order of the special cases; they stay as they are through each step of TASK-0116.

## State on 1.1.24 (2026-12-08, ADR-0029 step 2)
16 of 16 pass (the 3 that failed on 1.1.23 among them; `alternatives_inside_a_lambda_with_two_types_do_not_build` prints `[one, 2]` on 1.1.23). The other cases of the suite give what they gave on 1.1.23; the two error cases `alternatives/a_captured_text_used_as_a_number_does_not_build` and `checks/a_type_variable_bound_twice_inside_an_alternative_does_not_build` keep their messages and get one more, from the walk, naming both types.

## Unit cases of the module `infer` (ADR-0029 step 1)
`src/test/ridgun/test infer.ridgun`, built with `--strict` and run: 20 checks on types written by hand.
- low: Int and Int are one; Int and String give an error naming both; an unknown takes Int; an unknown called with an Int whose result is a Bool is `(Int => Bool)`.
- middle: RG-125 in both orders gives a Bool; `a + b` then `b` a text, and the other way, give a String; the one default (a number no use fixed is an Int) and that it leaves a fixed unknown alone; a String where a number is needed; a number and a text made one; `identity` at two calls; one variable twice in a signature.
- high: the occurs check; `map (x => x > 1) [1, 2, 3]` gives `[Bool]`; a function that gives a function; the text of a type with arguments.
- order and speed: 2 001 unknowns made one forward and backward, all Int; the whole run 22 ms (union by rank; 1.7 s without it).
- `tests/runtime/run-infer.sh`: the unit checks on LLVM and on the pure x86-64 encoder; their peak memory under 64 MB (6.5 MB measured); without `import infer` its names are not seen. Since 1.1.24 also the walk: a program of alternatives and lambdas prints the same on both targets; `ridgunc check` of n functions with lifted alternatives grows by the rule of tests/runtime/growth.sh (ASSUMPTIONS A35, A36): its instructions from n = 400 and its peak memory from n = 800, each at n, 2n and 3n, the second step under 1.2 times the first (1.1.68.51; up to 1.1.68.50 the check of 1 600 took less than 3 times that of 800, 245 and 128 ms); the build of 1 600 stays under 1 GB (85 MB measured).

## Scopes as maps by name (1.1.50, ADR-0018 note, FINDINGS A144)
| Test | What it checks |
|---|---|
| `type-inference/a_scope_gives_the_last_binding_of_a_name` | The scopes, now maps by name, give the binding the lists gave: a parameter named as a function hides it, a lambda's parameter hides a local, a constructor of two types is taken by the type its use needs (result, context). |
| `tests/runtime/run-infer.sh` (the scopes of the checker) | `ridgunc check` of n declared types named by one function grows by the rule of growth.sh: instructions from n = 400, peak memory from n = 800 (1.1.68.51; up to 1.1.68.50 the check of 1600 in less than 3 times that of 800: 1.1.49 363 and 1 416 ms, 1.1.50 130 and 283 ms); the build of the 1600 stays under 1 GB and prints 1282400 (speed, memory, result). |

Not covered: a block of many statements (the names of the block, `immuts`/`muts`, are lists up to the next step of the note).

## Places taken from a result (1.1.64, FINDINGS A177)
- `tuples/places_written_from_a_result_of_another_size_do_not_build` (errors, neighbours): `t_(0), t_(1) = three 5` stops the build at the place of the value, as names do (FINDINGS A117).
- `tuples/places_written_from_a_result_take_its_values` (result, neighbours, targets): places of two tensors in one line, and names with `_` beside them.
- Not covered: places of one tensor with indices of two dimensions (`t_(0, 1), t_(1, 0) = e`); the same statement, the same check.
