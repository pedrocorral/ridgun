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
  - tests/cases/arms/otherwise_ends_its_arms_and_an_outer_arm_follows.ridgun
  - tests/cases/arms/an_arm_after_otherwise_does_not_build.ridgun
  - tests/cases/arms/a_guard_after_otherwise_does_not_build.ridgun
  - tests/cases/arms/arms_on_a_tuple_written_in_place_make_no_tuple.ridgun
  - tests/cases/arms/arms_on_the_parameters_are_the_clauses_of_the_function.ridgun
  - tests/cases/arms/arms_on_the_parameters_lowered_as_clauses_leave_no_block.ridgun
  - tests/cases/strict/arms_on_the_parameters_fail_strict_mode.ridgun
  - tests/cases/strict/arms_that_cannot_be_clauses_pass_strict_mode.ridgun
  - tests/runtime/run-stable.sh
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
| `a_value_flows_into_pattern_arms` | AC 3, 4 | `Some n` and `(Some n)`, a literal, a constructor of two values, a tuple, a list, `otherwise`, `_` inside a pattern, the first arm wins, an arm whose result is guards |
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
| `guards_under_an_arm_end_with_otherwise` | AC 13 | guards under an arm end with `otherwise` and close with `\|.` before more arms; a condition on the arm goes on to the next arm; no arm matches: the no-match error |
| `a_guard_block_without_otherwise_does_not_build` | AC 13 | a clause whose guards fall to the next clause is refused; the message names the function, `otherwise` and `and` |
| `a_guard_block_under_an_arm_without_otherwise_does_not_build` | AC 13 | guards under an arm without `otherwise` are refused |
| `an_arm_written_with_underscore_alone_does_not_build` | AC 13 | `\| _ =>` is refused and the message names `otherwise`; `Some _` builds |
| `arms_on_a_tuple_written_in_place_make_no_tuple` | AC 14 | arms on `(n, acc, k)`, the parameters, with literals, `_` and `and`: same result as clauses, no more than their time and a tenth over 50 000 000 calls (`-- no-strict`: `--strict` refuses the form). 1.1.4 took 1.5 to 1.65 times the time and fails it; up to 1.1.4 the bound was twice the time |
| `names_captured_by_arms_and_lambdas_keep_their_types` | AC 8 | a captured list, texts, Reals, a name bound in the body, arms inside arms, a lambda given to `map` |
| `an_arm_takes_a_list_pattern_without_parentheses` | AC 3 | `x:rest` and `x:y:_ and x < y` without parentheses; `Some (x:xs)` |
| `a_captured_text_used_as_a_number_does_not_build` | AC 8 | a captured text is a text inside the arms |
| `strict/names_bound_by_an_arm_pass_strict_mode` | AC 3 | `--strict` takes a name with `_` bound by an arm pattern as a local: one value, two values in place inside a body (as the whole body they are clauses, Arms 12), with `and` |
| `strict/a_lone_otherwise_fails_strict_mode` | Guards 7 | `--strict` refuses a guard block and arms whose only line is `\| otherwise => e`; without it they build |
| `tuples/names_in_parentheses_before_equals_do_not_build` | ADR-0025 | `(fa, fb) = e` is refused with a message that names `fa, fb = e` |
| `arms/otherwise_ends_its_arms_and_an_outer_arm_follows` | AC 15 | Inner arms and guards that end with `otherwise`, followed by an outer arm or guard with no `|.`: the outer one is taken (`kind Nothing 0` gives `none`, which 1.1.2 refused at run time); the same with `|.` after the inner `otherwise`; arms that end on a constructor still closed with `|.` before a statement |
| `arms/an_arm_after_otherwise_does_not_build` | AC 15 | An arm after `\| otherwise =>` at the same level is refused; the message says it is never reached |
| `arms/a_guard_after_otherwise_does_not_build` | AC 15 | The same for a guard after `\| otherwise =>` |
| `arms/arms_on_the_parameters_are_the_clauses_of_the_function` | AC 16 | Arms on the parameters lowered as clauses (Arms 12): a literal, a constructor, names, a `_` whose parameter the result uses, conditions closed by an arm of the same pattern, a condition followed by `otherwise`, a parameter left out of the tuple, the parameters in another order, an earlier clause; and arms that stay arms (a result that uses a parameter its pattern replaced, a tuple that is not only parameters, a last arm that does not take every value). The same output with 1.1.4, which kept them all as arms, and on LLVM and x86-64 (`-- no-strict`) |
| `arms/arms_on_the_parameters_lowered_as_clauses_leave_no_block` | AC 16 (memory) | A million calls of arms on the parameters lowered as clauses, written by hand as guards and as clauses that fall to the next one, each call making a text, a `Maybe` and a list, leave no block |
| `strict/arms_on_the_parameters_fail_strict_mode` | AC 16 | `--strict` refuses arms that can be written as clauses; the message names the function and `stable format` |
| `strict/arms_that_cannot_be_clauses_pass_strict_mode` | AC 16 | `--strict` takes arms on the parameters that cannot be written as clauses: a condition followed by `otherwise`, a result that uses a replaced parameter, a tuple that is not only parameters, a last arm that does not take every value |
| `tests/runtime/run-stable.sh` (arms on the parameters) | AC 16 | `stable format` writes the arms that can be clauses as clauses and leaves the others; a second run changes nothing; the program gives the same output before and after, and the result builds with `--strict` (TS-TOOL-001) |

## Not covered
- Arms in a program of several modules (a constructor of another module in an arm).
- A tensor pattern in an arm.
- The no-match error names the lifted function (`__rg_lambda_0`), not the arms.
- Spread arms whose tuple elements are lambdas or arms themselves (lifted after the arms); a tuple arm that captures names (the captures go first, as for other arms) is covered only by the compiler's own sources.
- Arms 12 inside a library in `.stable/deps`: covered by `tests/runtime/run-cases-as-dependency.sh`, which builds every case with all but `main` as a library, not by a case of its own.
- The compiler's own sources hold about twenty clauses of arms on a tuple of names, none of which can be written as clauses (`stable format` changes none of them, checked on 1.1.5); those that pass points 1–4 are lowered as clauses that fall to the next one. The fixed point checks them, not one case each.
- The compiler's own sources are the wide test of the rewrite of the falling guard blocks into arms (about 340 blocks); the fixed point and the suites check them, not one case each.
