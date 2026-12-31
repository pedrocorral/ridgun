---
id: TS-COMP-014
title: A line that leaves a Result with no word does not build, and every example of the language prints what it says
level: functional
covers: [FR-COMP-014]
status: automated
automated_in:
  - tests/cases/parallel/a_line_may_end_in_a_name_for_each_part_of_its_value.ridgun
  - tests/cases/parallel/a_line_that_ends_in_more_names_than_its_value_has_parts_does_not_build.ridgun
  - tests/cases/functions/a_line_that_leaves_a_result_with_no_word_does_not_build.ridgun
  - tests/cases/functions/a_group_of_lines_that_leaves_results_with_no_word_does_not_build.ridgun
  - tests/cases/functions/the_last_line_of_a_function_that_gives_nothing_leaves_no_result.ridgun
  - tests/cases/functions/a_result_left_by_a_mark_or_read_builds.ridgun
  - tests/runtime/run-examples.sh
---
# TS-COMP-014 — A Result is not left with no word

FR-COMP-014 point 4: a `Result` that nothing uses builds only when its line ends in `-> ()`. The rule is of the type, so it is
asked for a built-in and for a function of the program.

## What is checked
| Aspect | Where | What it asks |
|---|---|---|
| errors | `a_line_that_leaves_a_result_with_no_word_does_not_build` | one message for each such line, at the line, with the two ways to write it |
| errors | `a_group_of_lines_that_leaves_results_with_no_word_does_not_build` | the `\|\|` lines with no name that end a function leave the value of each |
| errors, neighbours | `the_last_line_of_a_function_that_gives_nothing_leaves_no_result` | the last line of a function, and of an arm, is a line as any other; one of another type is left as before |
| result, neighbours | `a_result_left_by_a_mark_or_read_builds` | with `-> ()` it builds and the call acts; a type of the program named `Result` that says nothing of a failure is left as any value |
| result, targets | `run-examples.sh` | each program of `docs/examples/` builds and prints its text of `tests/examples/`, but for those left out with a reason |

## Not covered here
- Points 1 to 3, and the lines that act: TS-UNIT-001, TS-COMP-064 and TS-COMP-066.
