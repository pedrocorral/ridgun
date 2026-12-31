---
id: TS-COMP-087
title: With --strict, a call with three calls one inside another in its operands does not build, and what is no call adds no depth
level: functional
covers: [FR-COMP-051]
status: automated
automated_in:
  - tests/cases/lists/a_list_one_of_two_ways_gives_is_mapped_where_the_caller_keeps_it.ridgun
  - tests/cases/agents/a_message_in_a_parallel_line_nobody_uses_is_refused.ridgun
  - tests/cases/agents/messages_in_parallel_lines_that_are_used_are_all_given_and_have_no_order.ridgun
  - tests/cases/strict/a_call_four_calls_deep_builds_without_strict.ridgun
  - tests/cases/strict/a_call_four_calls_deep_does_not_build.ridgun
  - tests/cases/strict/a_call_three_calls_deep_builds.ridgun
  - tests/cases/strict/a_constructor_between_two_calls_hides_no_depth.ridgun
  - tests/cases/strict/a_formula_between_two_calls_hides_no_depth.ridgun
  - tests/cases/strict/a_lambda_and_a_value_in_a_text_are_counted_on_their_own.ridgun
  - tests/cases/strict/a_lambda_with_a_call_four_deep_does_not_build.ridgun
  - tests/cases/strict/lines_under_a_call_take_the_place_of_the_nested_call.ridgun
  - tests/cases/strict/the_steps_of_a_pipe_add_no_depth.ridgun
  - tests/cases/strict/what_is_no_call_adds_no_depth.ridgun
---
# TS-COMP-087 — A call nested deeper than two is refused by strict mode

A line that nests four calls is read from its middle outwards. FR-COMP-051 has strict mode refuse it and offers three forms that say
the same in the order it is done: a pipe, `||` lines under the call, and values with a name. The three give the program the nested line gave.

## What is checked
| Aspect | What it asks |
|---|---|
| errors | a call of depth 3 stops the build at its place, with the depth and how to write it; so does one inside a lambda |
| errors, neighbours | a formula, a constructor or a subscript between two of the calls hides no level |
| result, neighbours | a call of depth 2 builds; so does one of depth 3 when strict mode is not asked |
| result, neighbours | a formula, a word operator, a subscript, a name with no argument, a constructor, a lambda and a value in a text add no level |
| result, context | five steps as a pipe, with `_` and without, and `||` lines under a call in any order, give the value of the nested call |

## Not checked here
- The sources of the compiler and of the tests keep the rule: `run-strict.sh` and the build of the unit files ask it.
- That the three forms cost what the nested line costs: `perf/one_computation_written_as_calls_a_pipe_names_and_lines_costs_the_same`.
