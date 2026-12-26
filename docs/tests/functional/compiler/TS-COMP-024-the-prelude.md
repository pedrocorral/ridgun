---
id: TS-COMP-024
title: The prelude helpers work without an import, lose to other definitions and cost linear time or less; a list item put back is not a copy
level: functional
covers: [FR-COMP-024]
status: automated
automated_in:
  - tests/cases/lists/an_item_put_back_by_another_function_is_not_a_copy.ridgun
  - tests/cases/lists/an_item_put_back_is_not_a_copy.ridgun
  - tests/cases/lists/prelude_helpers_without_import.ridgun
  - tests/cases/lists/prelude_names_lose_to_local_definitions.ridgun
  - tests/cases/perf/prelude_helpers_are_linear.ridgun
  - tests/cases/lists/what_the_run_time_keeps_of_a_list_is_read_not_walked.ridgun
  - tests/cases/lists/list_nth_or_last_or_and_drop_at_their_edges.ridgun
  - tests/cases/lists/what_a_list_read_takes_is_freed.ridgun
  - tests/cases/lists/a_definition_of_the_program_comes_before_the_list_built_ins.ridgun
  - tests/cases/lists/the_list_built_ins_are_values_and_work_in_lambdas_and_agents.ridgun
  - tests/cases/lists/list_len_of_a_text_is_a_type_error.ridgun
  - tests/cases/checks/a_program_does_not_offer_work_whose_handle_another_thread_would_finish.ridgun
  - tests/cases/checks/a_program_does_not_name_the_type_of_the_handle_of_offered_work.ridgun
---
# TS-COMP-024 — The prelude

## Preconditions / fixtures
- The compiler under test: `bin/ridgunc` (or `RIDGUNC=<path>`).
- Run the cases with `sh tests/run-groups.sh lists perf`. Each case is built and run with the LLVM back end and with the pure x86-64 encoder.
- `FLAGS=--wasm sh tests/run-groups.sh lists perf` runs the same cases on WebAssembly.
- Three cases have bounds of time (`max-ms`) and memory (`max-rss-mb`). The runner checks the time bound with the LLVM back end only. Do not run them under `nice`.
- Level: four cases check a result; three of the five also check a bound of time or memory. The level of the TS is `functional`.

## Steps / inputs
| Test file | What it checks |
|---|---|
| `tests/cases/lists/prelude_helpers_without_import.ridgun` | The eight helpers work with no `import`, on `Int`, `String`, tuples and ADTs. `list take` and `list drop` accept `n <= 0` and `n` past the end. `list nth or` and `list last or` give the default when there is no element. |
| `tests/cases/lists/prelude_names_lose_to_local_definitions.ridgun` | A definition of the program with a prelude name wins, with no ambiguity error. The other helpers stay available. `import prelude` does nothing. |
| `tests/cases/perf/prelude_helpers_are_linear.ridgun` | `list reverse` of 1 000 000 elements and `str join` of 200 000 strings end inside 3 000 ms and 256 MB. |
| `tests/cases/lists/what_the_run_time_keeps_of_a_list_is_read_not_walked.ridgun` | `list len`, `list nth or`, `list last or` and `list drop`: 200 000 rounds of the four on a list of 200 000 numbers end inside 2 000 ms (1.1.54, FINDINGS A157; up to 1.1.53 more than 30 minutes). |
| `tests/cases/lists/list_nth_or_last_or_and_drop_at_their_edges.ridgun` | The four at their edges: an index below 0, at the length and past it, an empty list, a drop of 0, below 0, of the length and past it; a dropped list read and dropped again; a list after `(_:t)`; a dropped list joined with another while the first stays whole; texts, tuples and constructors as elements. |
| `tests/cases/lists/what_a_list_read_takes_is_freed.ridgun` | 300 lists of 100 000 numbers read by the four and dropped to nothing stay inside 40 MB: the reads free what they take, and a drop of all the elements keeps no vector. |
| `tests/cases/lists/a_definition_of_the_program_comes_before_the_list_built_ins.ridgun` | A program's own `list len` and `list nth or` are the ones called, with no ambiguity error, now that the four are built-ins (ADR-0033 rule 2). |
| `tests/cases/lists/the_list_built_ins_are_values_and_work_in_lambdas_and_agents.ridgun` | The four as a function value given to `map`, in a lambda, in `||map` and in the step of an agent. |
| `tests/cases/lists/list_len_of_a_text_is_a_type_error.ridgun` | `list len "abc"` does not build: the type error names the operand and `[A]`. |
| `tests/cases/lists/an_item_put_back_is_not_a_copy.ridgun` | A function takes the first item of a list of 250 000 items and puts it back. It gives the list back with no copy, 2 400 times, inside 1 500 ms and 300 MB. An item that is not the one taken makes a new list, and the first list stays as it was. |
| `tests/cases/lists/an_item_put_back_by_another_function_is_not_a_copy.ridgun` | The same when one function takes the item and another function puts it back. Nothing is left alive at the end. |
| `tests/cases/checks/a_program_does_not_offer_work_whose_handle_another_thread_would_finish.ridgun` | `offer` and `finish` are names of the runtime library alone: a program that offers work by hand and finishes it on other threads does not build. |
| `tests/cases/checks/a_program_does_not_name_the_type_of_the_handle_of_offered_work.ridgun` | `Offered`, the type of that handle, in a field of a record does not build. |

## Expected results (map to acceptance criteria)
FR-COMP-024 has no section "Acceptance criteria". The bullets below use the numbered points of its section "Requirements".
- FR-COMP-024 point 1 (always there) → `prelude_helpers_without_import.ridgun`, `prelude_names_lose_to_local_definitions.ridgun` (the line `import prelude`).
- FR-COMP-024 point 2 (lowest priority) → partly: `prelude_names_lose_to_local_definitions.ridgun` and `a_definition_of_the_program_comes_before_the_list_built_ins.ridgun` prove it for a definition in the current module. A definition in an imported module is not proven by an automated test of this TS; `tests/runtime/run-modules.sh` (TS-COMP-032) proves it for a library bundle that defines `list len` (FR-COMP-032 AC-9).
- FR-COMP-024 point 3 (generic) → `prelude_helpers_without_import.ridgun` (`Int`, `String`, tuples, ADTs), `list_nth_or_last_or_and_drop_at_their_edges.ridgun` (texts, tuples, constructors, lists of lists). Partly for records: no case uses a record as the element type.
- FR-COMP-024 point 4 (cost) → `what_the_run_time_keeps_of_a_list_is_read_not_walked.ridgun` (constant time of the four, a bound of time), `what_a_list_read_takes_is_freed.ridgun` (their memory), `prelude_helpers_are_linear.ridgun` (linear time and constant stack for `list reverse` and `str join`). "A program that calls none of them is no larger than before" is not proven by an automated test of this TS.
- FR-COMP-024 point 5 (`ridgunc prelude` prints the source) → not proven by an automated test of this TS.
- beyond the criteria → `an_item_put_back_is_not_a_copy.ridgun` and `an_item_put_back_by_another_function_is_not_a_copy.ridgun` prove that `[item] :: rest` gives the matched list back without a copy when the item is the one taken from it (`docs/etc/lists_and_concatenation.md`). FR-COMP-024 does not state this promise in a numbered point.

## Not covered here (to avoid duplication)
- ARM64: not run; the four built-ins are calls of the run time (`__rg_rt_builtin`), and the ARM64 run time is TASK-0096.
- see TS-COMP-011 for the other bounds of time and memory of list operations (`tests/cases/perf/`).
- see TS-COMP-027 and TS-COMP-011 for `real to str`, `str to real`, `real to bits` and `real from bits`, which FR-COMP-027 puts in the prelude.
- A library that defines a prelude name is FR-COMP-032 AC-9 (`tests/runtime/run-modules.sh`).
- Helpers that take a function, maps and sets are out of the scope of FR-COMP-024.

## Tests that got the marker on 2026-11-25
These files proved a criterion of this TS, or a point of its requirement, and carried no marker. They carry `@tests TS-COMP-024` now and are in `automated_in`. What each one proves, as it was written when the list was made:

- `src/test/ridgun/test list rebuild.ridgun` was deleted on os2/warp (step 5 of 08) with the old lowering it read; the two `an_item_put_back` cases check the run-time side.
