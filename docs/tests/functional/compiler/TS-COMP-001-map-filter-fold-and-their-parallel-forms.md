---
id: TS-COMP-001
title: map, filter and fold take functions by name, and the parallel forms give the same lists in the same order
level: functional
covers: [FR-COMP-001]
status: automated
automated_in:
  - tests/cases/tensors/a_map_that_stacks_more_elements_than_a_tuple_has_parts.ridgun
  - tests/cases/tensors/results_of_a_map_of_one_count_and_two_shapes_stop_the_run.ridgun
  - tests/cases/functions/a_value_piped_into_a_function_value_is_its_first_operand.ridgun
  - tests/cases/functions/a_value_applied_that_is_no_function_is_said_by_its_name.ridgun
  - tests/cases/functions/the_forms_of_the_language_made_a_million_times_keep_memory_and_time.ridgun
  - src/test/ridgun/test core language.ridgun
  - tests/cases/functions/builtin_passed_to_map.ridgun
  - tests/cases/functions/a_function_of_many_words_is_given_as_a_value.ridgun
  - tests/cases/functions/function_value_with_list_argument.ridgun
  - tests/cases/functions/function_values.ridgun
  - tests/cases/lists/map_filter_fold.ridgun
  - tests/cases/lists/parallel_map_and_filter_match_the_sequential_ones.ridgun
  - tests/cases/lists/parallel_map_filter.ridgun
  - tests/cases/parallel/a_piece_with_lines_and_a_map_of_its_own_gives_the_values_of_one_thread.ridgun
---
# TS-COMP-001 — map, filter and fold, and their parallel forms

## Preconditions / fixtures
- The compiler `bin/ridgunc` is built (or `RIDGUNC` names another build).
- The LLVM tools (`opt`, `llc`) and `ld` are installed. The runner builds each case for LLVM and for the pure x86-64 encoder (`--target x86_64-elf`).
- Run the two groups: `sh tests/run-groups.sh functions lists`.
- Run the same cases for WebAssembly: `FLAGS=--wasm sh tests/run-groups.sh functions lists`.
- Every build uses `--strict`.

## Steps / inputs
| Test file | What it checks |
|---|---|
| `tests/cases/functions/a_function_of_many_words_is_given_as_a_value.ridgun` | AC4: functions of 5, 6 and 7 words given by name to `map`, `filter` and `fold` give what a lambda gives; `add one` is still chosen beside `add one to the number`; a 4-word name as before. The suite builds it in strict mode, for WebAssembly, and with all but `main` in a library in `.stable/deps` (the gate). |
| `tests/cases/functions/builtin_passed_to_map.ridgun` | A builtin function given by name to `map` and to `fold` runs: `int to str` and `str len` through `map`, `str concat` through `fold`. |
| `tests/cases/functions/a_value_piped_into_a_function_value_is_its_first_operand.ridgun` | A value piped into an application of a function value is its first operand or goes at its `_`; a lambda as a stage takes it (FINDINGS A168) (result, targets, neighbours) |
| `tests/cases/functions/a_value_applied_that_is_no_function_is_said_by_its_name.ridgun` | A parameter that is no function, applied in a pipe, is said by its name at its place (FINDINGS A168) (errors, context) |
| `tests/cases/functions/the_forms_of_the_language_made_a_million_times_keep_memory_and_time.ridgun` | A lambda, a pipe into a function value, an application of a value, a record update and a field write, each a million times, within 20 MB and 4 s on every target (ADR-0043) (result, memory, speed, targets) |
| `tests/cases/lists/parallel_map_and_filter_match_the_sequential_ones.ridgun` | `\|\|map` and `\|\|filter` give the same lists as `map` and `filter`, in the same order. The lists are empty, short, of exactly 8 elements, of odd length and of 1 000 elements. The functions are named functions, closures and a function that gives texts. A `\|\|map` runs inside a `\|\|map`. A list is used again after a `\|\|map`. |
| `tests/cases/lists/the_collection_is_the_first_operand_of_map_filter_and_fold.ridgun` | The collection is the first operand (ADR-0033 point 4): `xs map f`, `xs -> map f` and `map xs f` give one list, and the same for `filter` and `fold`; `fold` takes the function, then the initial value; a chain without arrows and one with them give one total; functions of two and three words. |
| `tests/cases/lists/map_with_the_function_first_is_a_type_error.ridgun` | The order of 1.1.31, `map double [1, 2]`, does not build: `double` takes the operand after it and `map` has one operand of its two. |
| `tests/cases/tensors/map_in_place_writes_each_element.ridgun` | `map f in t_ij` and `\|\|map f in t_ij` write each element of a tensor in place (the templates `map _ in _`, `\|\|map _ in _`). |
| `src/test/ridgun/test core language.ridgun` | Unit suite (run by `bin/stable test`): `map`, `\|\|map`, `filter`, `\|\|filter` with functions given by name give the same lists (`[2, 4, 6, 8, 10]`, `[2, 4, 6]`), and `fold add pair 0 [1, 2, 3, 4, 5]` gives `15`. |
| `tests/cases/parallel/a_piece_with_lines_and_a_map_of_its_own_gives_the_values_of_one_thread.ridgun` | In each piece of a `\|\|map`, `\|\|` lines that read the results of others, one of them a function value, run by the pieces of a second `\|\|map`: 4 000 and 32 000 pieces give the sums of one thread. |

## Expected results (map to acceptance criteria)
- FR-COMP-001 AC1 → `map_filter_fold.ridgun` prints `[1, 4, 9, 16]` for `[1, 2, 3, 4] map square`; `parallel_map_filter.ridgun` prints the same for the parallel form and proves that `||map` equals `map` on 2 000 elements. `parallel_map_and_filter_match_the_sequential_ones.ridgun` proves that `xs ||map f` equals `xs map f` for other lists and functions. `test core language.ridgun` asserts `map` and `||map` of a doubling function on `[1, 2, 3, 4, 5]`.
- FR-COMP-001 AC2 → `map_filter_fold.ridgun` prints `[2, 4]` for `filter is even [1, 2, 3, 4]`; `parallel_map_filter.ridgun` prints the same for the parallel form and proves that `||filter` equals `filter` on 2 000 elements. `parallel_map_and_filter_match_the_sequential_ones.ridgun` prints `[2, 4, 6, 8, 10, 12]` for the even numbers of 1 to 12. `test core language.ridgun` asserts `filter` and `||filter` on `[1, 2, 3, 4, 5, 6]`.
- FR-COMP-001 AC3 → `map_filter_fold.ridgun` prints `10` for `fold add 0 [1, 2, 3, 4]`. `builtin_passed_to_map.ridgun` proves a left `fold` with the builtin `str concat` (`abc`). `test core language.ridgun` asserts `fold add pair 0 [1, 2, 3, 4, 5]` is `15`.
- beyond the criteria → `builtin_passed_to_map.ridgun` proves that a builtin is a function value like a function of the program (statement, point 1). `parallel_map_and_filter_match_the_sequential_ones.ridgun` proves the order of the result for empty lists, closures that capture a local, nested `||map`, and a list that has two uses.

## Not covered here (to avoid duplication)
- see TS-COMP-002 for the second marker of `builtin_passed_to_map.ridgun`.
- see TS-COMP-011 for the cost of calls and for function values called with more arguments than parameters.
- see TS-COMP-021 for `sort by`, and TS-COMP-024 for the list helpers of the prelude.
- see TS-COMP-009 for agents. FR-COMP-009 AC-5 names the worker pool that `||map` and `||filter` use.
- This TS does not measure that `||map` uses more than one thread.

## Tests that got the marker on 2026-11-25
These files proved a criterion of this TS, or a point of its requirement, and carried no marker. They carry `@tests TS-COMP-001` now and are in `automated_in`. What each one proves, as it was written when the list was made:

- `tests/cases/lists/map_filter_fold.ridgun` → FR-COMP-001 AC1, AC2, AC3 (the exact values of the criteria).
- `tests/cases/lists/parallel_map_filter.ridgun` → FR-COMP-001 AC1, AC2 (order kept on 2 000 elements).
- `tests/cases/functions/function_values.ridgun` → FR-COMP-001 statement point 1 (a function name is a value); no criterion states it.
- `tests/cases/functions/function_value_with_list_argument.ridgun` → FR-COMP-001 statement point 1; no criterion states it. It also names FR-COMP-009.
- `src/test/ridgun/test core language.ridgun` → FR-COMP-001 AC1, AC2, AC3 with other lists than those of the criteria (`[2, 4, 6, 8, 10]`, `[2, 4, 6]`, `15`). It carried `@tests FR-COMP-001`, a requirement id in the place of a TS id; the line is `@tests TS-COMP-001` now.
