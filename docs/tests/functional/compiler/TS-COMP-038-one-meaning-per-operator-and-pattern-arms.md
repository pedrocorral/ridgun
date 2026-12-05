---
id: TS-COMP-038
title: Guards give with `=>`, a value flows into pattern arms, the optional type is `Maybe`
level: functional
covers: [FR-COMP-038]
status: automated
automated_in:
  - tests/cases/arms/guards_give_their_result_with_the_fat_arrow.ridgun
  - tests/cases/arms/a_guard_written_with_equals_does_not_build.ridgun
  - tests/cases/arms/a_value_flows_into_pattern_arms.ridgun
  - tests/cases/arms/arms_that_match_nothing_stop_the_program.ridgun
  - tests/cases/arms/arms_inside_main_run_different_blocks.ridgun
  - tests/cases/arms/arms_in_parentheses_are_a_function.ridgun
  - tests/cases/arms/maybe_nothing_and_some_are_the_optional_type.ridgun
  - tests/cases/arms/option_and_none_do_not_build.ridgun
  - tests/cases/arms/arms_cost_no_more_than_a_function_with_clauses.ridgun
  - tests/cases/arms/arms_in_a_loop_keep_their_memory.ridgun
---
# TS-COMP-038 — one meaning per operator, pattern arms, `Maybe`

## How to run
- `sh tests/run-groups.sh arms`: each case is built with the LLVM back end and with the pure x86-64 encoder.
- `FLAGS=--wasm sh tests/run-groups.sh arms`: the same cases for WebAssembly.
- AC 11 (the fixed point): the compiler built by itself twice gives the same binary.

## Cases
| Case | Criterion | What it checks |
|---|---|---|
| `guards_give_their_result_with_the_fat_arrow` | AC 1 | plain guards, a block result, nested guards closed with `\|.`, guards in a binding |
| `a_guard_written_with_equals_does_not_build` | AC 2 | the message for `\| c = e` |
| `a_value_flows_into_pattern_arms` | AC 3, 4 | `Some n` and `(Some n)`, a literal, a constructor of two values, a tuple, a list, `otherwise`, `_`, the first arm wins, an arm whose result is guards |
| `arms_that_match_nothing_stop_the_program` | AC 5 | the no-match error and status 1 |
| `arms_inside_main_run_different_blocks` | AC 6 | arms as statements, a `mut` field written in an arm, `\|.` back to the statements after them |
| `arms_in_parentheses_are_a_function` | AC 7, 8 | a pipeline step on several lines, `map`, `filter`, a parameter, a captured name |
| `maybe_nothing_and_some_are_the_optional_type` | AC 9 | signatures, clauses, a tensor of `Maybe`, equality, `echo` |
| `option_and_none_do_not_build` | AC 10 | the message for `Option` and `None` |
| `arms_cost_no_more_than_a_function_with_clauses` | speed | arms given to a function take no more than 1.1 times a named function with the same clauses |
| `arms_in_a_loop_keep_their_memory` | memory | a million calls of arms that make texts stay under 20 MB |
| `arms_add_to_a_list_they_captured` | AC 8 | arms after `->` and in parentheses add to a captured list with `::` |
| `a_value_that_is_not_a_list_beside_concat_does_not_build` | AC 8 | a number beside `::` inside arms is still refused |
| `an_arm_with_and_is_taken_only_when_its_condition_holds` | AC 12 | `and` after a constructor, `Some (x:xs)`, a tuple, a name, arms in parentheses with a captured name |
| `guards_under_an_arm_that_all_fail_go_to_the_next_arm` | AC 13 | guards under an arm with and without a condition; no arm matches: the no-match error |
| `names_captured_by_arms_and_lambdas_keep_their_types` | AC 8 | a captured list, texts, Reals, a name bound in the body, arms inside arms, a lambda given to `map` |
| `an_arm_takes_a_list_pattern_without_parentheses` | AC 3 | `x:rest` and `x:y:_ and x < y` without parentheses; `Some (x:xs)` |
| `a_captured_text_used_as_a_number_does_not_build` | AC 8 | a captured text is a text inside the arms |

## Not covered
- Arms in a program of several modules (a constructor of another module in an arm).
- A tensor pattern in an arm.
- The no-match error names the lifted function (`__rg_lambda_0`), not the arms.
