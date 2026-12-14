---
id: TS-COMP-038
title: Guards give with `=>`, a value flows into pattern alternatives, the optional type is `Maybe`
level: functional
covers: [FR-COMP-038]
status: automated
automated_in:
  - tests/cases/alternatives/guards_give_their_result_with_the_fat_arrow.ridgun
  - tests/cases/alternatives/the_values_of_alternatives_with_conditions_keep_their_types.ridgun
  - tests/cases/alternatives/alternatives_that_give_a_text_and_a_number_do_not_build.ridgun
  - tests/cases/alternatives/the_value_of_text_alternatives_used_as_a_number_does_not_build.ridgun
  - tests/cases/alternatives/the_values_of_two_alternatives_join_as_texts.ridgun
  - tests/cases/alternatives/a_guard_written_with_equals_does_not_build.ridgun
  - tests/cases/alternatives/a_value_flows_into_pattern_alternatives.ridgun
  - tests/cases/alternatives/alternatives_that_leave_a_value_do_not_build.ridgun
  - tests/cases/alternatives/alternatives_inside_main_run_different_blocks.ridgun
  - tests/cases/alternatives/alternatives_in_parentheses_are_a_function.ridgun
  - tests/cases/alternatives/maybe_nothing_and_some_are_the_optional_type.ridgun
  - tests/cases/alternatives/option_and_none_do_not_build.ridgun
  - tests/cases/alternatives/alternatives_cost_no_more_than_a_function_with_clauses.ridgun
  - tests/cases/alternatives/alternatives_in_a_loop_keep_their_memory.ridgun
  - tests/cases/alternatives/otherwise_ends_its_alternatives_and_an_outer_alternative_follows.ridgun
  - tests/cases/alternatives/an_alternative_after_otherwise_does_not_build.ridgun
  - tests/cases/alternatives/a_guard_after_otherwise_does_not_build.ridgun
  - tests/cases/alternatives/alternatives_on_a_tuple_written_in_place_make_no_tuple.ridgun
  - tests/cases/alternatives/alternatives_on_the_parameters_are_the_clauses_of_the_function.ridgun
  - tests/cases/alternatives/alternatives_on_the_parameters_lowered_as_clauses_leave_no_block.ridgun
  - tests/cases/strict/alternatives_on_the_parameters_fail_strict_mode.ridgun
  - tests/cases/strict/alternatives_that_cannot_be_clauses_pass_strict_mode.ridgun
  - tests/runtime/run-stable.sh
---
# TS-COMP-038 — one meaning per operator, pattern alternatives, `Maybe`

## How to run
- `sh tests/run-groups.sh alternatives`: each case is built with the LLVM back end and with the pure x86-64 encoder.
- `FLAGS=--wasm sh tests/run-groups.sh alternatives`: the same cases for WebAssembly.
- AC 11 (the fixed point): the compiler built by itself twice gives the same binary.

## Cases
| Case | Criterion | What it checks |
|---|---|---|
| `guards_give_their_result_with_the_fat_arrow` | AC 1 | plain guards, a block result, nested guards ended by the column of the next line, guards in a binding |
| `a_guard_written_with_equals_does_not_build` | AC 2 | the message for `\| c = e` |
| `a_value_flows_into_pattern_alternatives` | AC 3, 4 | `Some n` and `(Some n)`, a literal, a constructor of two values, a tuple, a list, `otherwise`, `_` inside a pattern, the first alternative wins, an alternative whose result is guards |
| `alternatives_that_leave_a_value_do_not_build` | AC 5 | since 1.1.56 (ADR-0040) the build stops, held by the function, and names `(Some _)`; up to 1.1.55 the program stopped with the no-match error and status 1 |
| `alternatives_inside_main_run_different_blocks` | AC 6 | alternatives as statements, a `mut` field written in an alternative, the next statement goes back to the statements after them |
| `alternatives_in_parentheses_are_a_function` | AC 7, 8 | a pipeline step on several lines, `map`, `filter`, a parameter, a captured name |
| `maybe_nothing_and_some_are_the_optional_type` | AC 9 | signatures, clauses, a tensor of `Maybe`, equality, `echo` |
| `option_and_none_do_not_build` | AC 10 | the message for `Option` and `None` |
| `alternatives_cost_no_more_than_a_function_with_clauses` | speed | alternatives given to a function take no more than 1.25 times a named function with the same clauses, the best of five runs of each (from 1.1.12; up to 1.1.11 one run and 1.1 times, which failed in about half the gates: the lifted function is the same IR as the named one, and the best times differ by 7 to 8 % from where the code lands in memory) |
| `alternatives_in_a_loop_keep_their_memory` | memory | a million calls of alternatives that make texts stay under 20 MB |
| `alternatives_add_to_a_list_they_captured` | AC 8 | alternatives after `->` and in parentheses add to a captured list with `::` |
| `a_value_that_is_not_a_list_beside_concat_does_not_build` | AC 8 | a number beside `::` inside alternatives is still refused |
| `an_alternative_with_and_is_taken_only_when_its_condition_holds` | AC 12 | `and` after a constructor, `Some (x:xs)`, a tuple, a name, alternatives in parentheses with a captured name |
| `guards_under_an_alternative_end_with_otherwise` | AC 13 | guards under an alternative end with `otherwise` before more alternatives; a condition on the alternative goes on to the next alternative; no alternative matches: the no-match error |
| `a_guard_block_without_otherwise_does_not_build` | AC 13 | a clause whose guards fall to the next clause is refused; the message names the function, `otherwise` and `and` |
| `a_guard_block_under_an_alternative_without_otherwise_does_not_build` | AC 13 | guards under an alternative without `otherwise` are refused |
| `an_alternative_written_with_underscore_alone_does_not_build` | AC 13 | `\| _ =>` is refused and the message names `otherwise`; `Some _` builds |
| `alternatives_on_a_tuple_written_in_place_make_no_tuple` | AC 14 | alternatives on `(n, acc, k)`, the parameters, with literals, `_` and `and`: same result as clauses, no more than their time and a tenth over 50 000 000 calls (`-- no-strict`: `--strict` refuses the form). 1.1.4 took 1.5 to 1.65 times the time and fails it; up to 1.1.4 the bound was twice the time. From 1.1.65 each form runs five times, in turn, and the best times are compared (tests/README.md) |
| `names_captured_by_alternatives_and_lambdas_keep_their_types` | AC 8, AC 19 | a captured list, texts, Reals, a name bound in the body, alternatives inside alternatives, a lambda given to `map`; for AC 19: alternatives whose result is `+` on captured texts or Reals give the caller no wrong Int (a first candidate of 1.1.21 did: "body has type Int, expected String") |
| `an_alternative_takes_a_list_pattern_without_parentheses` | AC 3 | `x:rest` and `x:y:_ and x < y` without parentheses; `Some (x:xs)` |
| `a_captured_text_used_as_a_number_does_not_build` | AC 8 | a captured text is a text inside the alternatives |
| `strict/names_bound_by_an_alternative_pass_strict_mode` | AC 3 | `--strict` takes a name with `_` bound by an alternative pattern as a local: one value, two values in place inside a body (as the whole body they are clauses, Alternatives 12), with `and` |
| `strict/a_lone_otherwise_fails_strict_mode` | Guards 7 | `--strict` refuses a guard block and alternatives whose only line is `\| otherwise => e`; without it they build |
| `tuples/names_in_parentheses_before_equals_do_not_build` | ADR-0025 | `(fa, fb) = e` is refused with a message that names `fa, fb = e` |
| `alternatives/otherwise_ends_its_alternatives_and_an_outer_alternative_follows` | AC 15 | Inner alternatives and guards that end with `otherwise`, followed by an outer alternative or guard: the outer one is taken (`kind Nothing 0` gives `none`, which 1.1.2 refused at run time); the same with `|.` after the inner `otherwise`; alternatives that end on a constructor still closed with `|.` before a statement |
| `alternatives/an_alternative_after_otherwise_does_not_build` | AC 15 | An alternative after `\| otherwise =>` at the same level is refused; the message says it is never reached |
| `alternatives/an_alternative_that_takes_every_value_ends_its_alternatives` | AC 18 (result, neighbours, context, targets) | Inner alternatives that end with `\| hit => hit` or `\| (a, b) => a + b`, followed by an outer alternative: the outer one is taken (`find 9 [1]` gives `-1`; 1.1.8 stopped at run time, and did not build the binding inside `main`), in a clause body, in a binding inside `main` and in alternatives used as a function of `map`; the same with `\|.`; a name with `and` and a constructor do not end the alternatives; both back ends |
| `alternatives/a_name_ends_text_alternatives_before_an_outer_alternative_with_a_condition` | AC 18 (result, neighbours) | The shape of the parser's lookup of a scoped name, written without `\|.` from 1.1.10 (from 1.1.11 `\|.` does not build): alternatives on a text ending with `\| hit => hit`, then an outer name with a condition and `otherwise`; each is taken for its values (1.1.8 stopped at run time) |
| `alternatives/an_alternative_after_one_that_takes_every_value_does_not_build` | AC 18 (errors) | An alternative after `\| k => k` at the same level is refused; the message names the alternative that takes every value |
| `tests/runtime/run-stable.sh` (alternatives that take every value) | AC 18 (result, neighbours) | `stable format` drops the `\|.` after `\| hit => hit` and after `\| (a, _) => a \|.`, keeps the outer alternative at its column and a guard on a name with its block; a second run changes nothing; from 1.1.11 the text with `\|.` does not build and the formatted one gives the values (TS-COMP-041) |
| `tests/runtime/run-parse-time.sh` (shape 7) | AC 18 (speed, memory) | 1000 and 2000 functions whose alternatives end with a name and a tuple of names, two levels deep, then an outer alternative: the phase "parse" of 2000 takes at most 3 times the one of 1000 plus 300 ms, the peak memory at most 3 times plus 100 MB, and the program prints the sum and the outer value (TS-COMP-013) |
| `alternatives/a_guard_after_otherwise_does_not_build` | AC 15 | The same for a guard after `\| otherwise =>` |
| `alternatives/alternatives_on_the_parameters_are_the_clauses_of_the_function` | AC 16 | Alternatives on the parameters lowered as clauses (Alternatives 12): a literal, a constructor, names, a `_` whose parameter the result uses, conditions closed by an alternative of the same pattern, a condition followed by `otherwise`, a parameter left out of the tuple, the parameters in another order, an earlier clause, patterns closed by `otherwise`; and alternatives that stay alternatives (a result that uses a parameter its pattern replaced, a tuple that is not only parameters). A last alternative that does not take every value does not build since 1.1.56 (ADR-0040, TS-COMP-046). The same output with 1.1.4, which kept them all as alternatives, and on LLVM and x86-64 (`-- no-strict`) |
| `alternatives/alternatives_on_the_parameters_lowered_as_clauses_leave_no_block` | AC 16 (memory) | A million calls of alternatives on the parameters lowered as clauses, written by hand as guards and as clauses that fall to the next one, each call making a text, a `Maybe` and a list, leave no block |
| `strict/alternatives_on_the_parameters_fail_strict_mode` | AC 16 | `--strict` refuses alternatives that can be written as clauses; the message names the function and `stable format` |
| `strict/alternatives_that_cannot_be_clauses_pass_strict_mode` | AC 16 | `--strict` takes alternatives on the parameters that cannot be written as clauses: a condition followed by `otherwise`, a result that uses a replaced parameter, a tuple that is not only parameters (a last alternative that does not take every value does not build since 1.1.56, ADR-0040) |
| `tests/runtime/run-stable.sh` (alternatives on the parameters) | AC 16 | `stable format` writes the alternatives that can be clauses as clauses and leaves the others; a second run changes nothing; the program gives the same output before and after, and the result builds with `--strict` (TS-TOOL-001) |
| `checks/a_type_variable_bound_to_two_types_does_not_build` | AC 17 | A generic function with its type variable bound to Int and then to String: the message of 1.1.6 |
| `alternatives/the_values_of_two_alternatives_join_as_texts` | AC 19 (result) | `a + c` on two names given by text alternatives prints `pp` and `pq!` (RG-123; 1.1.20 refused it: "body has type Int") |
| `alternatives/the_value_of_text_alternatives_used_as_a_number_does_not_build` | AC 19 (context) | `a * 3` on the value of text alternatives is refused (1.1.20 built it and printed `()`) |
| `alternatives/alternatives_that_give_a_text_and_a_number_do_not_build` | AC 19 (errors) | alternatives that give `"p"` and `1` are refused: "body has type Int, expected String" (1.1.20 built them) |
| `alternatives/the_values_of_alternatives_with_conditions_keep_their_types` | AC 19 (neighbours) | alternatives with `and` conditions and `otherwise`: two Reals add to `3.5`, two lists join to `[1, 2, 3]`, two texts join, one built by `int to str` |
| `checks/a_tensor_dimension_bound_to_two_sizes_does_not_build` | AC 17 | A symbolic dimension bound to 4 and to 3 in one call |
| `checks/a_name_bound_twice_without_mut_does_not_build` | AC 17 | A name bound twice without `mut` |
| `checks/a_guard_condition_that_is_not_a_bool_does_not_build` | AC 17 | A guard whose condition is an Int |
| `checks/a_clause_with_too_many_patterns_does_not_build` | AC 17 | A clause with two patterns for one parameter |
| `checks/an_unknown_constructor_in_a_pattern_does_not_build` | AC 17 | An unknown constructor; the body of that clause is not checked |
| `checks/a_type_variable_bound_twice_inside_an_alternative_does_not_build` | AC 17 (context) | The generic error inside the block of an alternative |
| `checks/a_name_bound_twice_inside_an_alternative_does_not_build` | AC 17 (context) | The `mut` error inside the block of an alternative |
| `checks/callees_generics_constructors_fields_and_agent_steps_are_typed` | AC 17 (result, targets) | A function given as a parameter, generic calls, constructors, a field written with `with`, two agents whose step is a lambda (state; state and reply), on both back ends |
| `checks/what_is_right_next_to_the_errors_builds` | AC 17 (neighbours) | Tensors of the same size, a field write that keeps the others, a `mut` name written again |
| `tests/runtime/run-parse-time.sh` (type check) | AC 17 (speed, memory) | The phase "typecheck and analysis" of 2000 such functions takes at most 3 times the one of 1000 plus 300 ms (about 950 ms with 1.1.6 and with 1.1.7), and the peak memory at most 3 times plus 100 MB |
| `tests/runtime/run-modules.sh` (where a name is found) | AC 17 (result, errors, neighbours, targets, context) | The module itself before its imports, direct imports before what they offer by `export`, functions, constructors and fields through two exports (also built for wasm32), a constructor and a field of a module not imported, names written with their module or its alias |
| `tests/runtime/run-parse-time.sh` (names offered by export) | AC 17 (speed, memory) | 200 and 400 modules reached through one facade with `export`: the phase "parse" (about 1050 ms for 400 with 1.1.7 and with 1.1.8) and the peak memory |
| `tests/runtime/run-module-names.sh` | AC 17 (speed, memory) | n modules that each declare `tag`, a record with the field `count` and functions that use both, the root declaring `tag` and `list take`: the instructions and the peak memory of `ridgunc check` at 200, 400 and 600 grow by two steps, the second under 1.2 times the first (tests/runtime/growth.sh, ASSUMPTIONS A35); a table of names for each body gave steps of 1.73 (FINDINGS E66); the program of 400 prints 407, on LLVM and on the pure x86-64 encoder |
| `tests/runtime/run-stable.sh` (clause heads, conditions, otherwise) | AC 17 (neighbours, result) | `stable format` writes guards, alternatives with a condition, `otherwise` that uses the parameters and alternatives on one value as 1.1.7 did, and the program gives the same output |

## Not covered
- The reading of a `where` line in the formatter is not covered: nothing calls it with its flag set (FINDINGS A35), so 1.1.8 left it as it was.
- AC 17 compares the type checker with 1.1.6 on the paths it rewrote; the other passes of the compiler were not rewritten. A generic function called with a lambda argument whose parameter has no type (`xs map (x => same x "a")`) builds with 1.1.6 and with 1.1.7: the type variable of the lambda takes any type.
- Alternatives in a program of several modules (a constructor of another module in an alternative).
- A tensor pattern in an alternative.
- The no-match error names the lifted function (`__rg_lambda_0`), not the alternatives.
- Spread alternatives whose tuple elements are lambdas or alternatives themselves (lifted after the alternatives); a tuple alternative that captures names (the captures go first, as for other alternatives) is covered only by the compiler's own sources.
- Alternatives 12 inside a library in `.stable/deps`: covered by `tests/runtime/run-cases-as-dependency.sh`, which builds every case with all but `main` as a library, not by a case of its own.
- The compiler's own sources hold about twenty clauses of alternatives on a tuple of names, none of which can be written as clauses (`stable format` changes none of them, checked on 1.1.5); those that pass points 1–4 are lowered as clauses that fall to the next one. The fixed point checks them, not one case each.
- The compiler's own sources are the wide test of the rewrite of the falling guard blocks into alternatives (about 340 blocks); the fixed point and the suites check them, not one case each.
