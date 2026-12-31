---
id: TS-COMP-047
title: Speed and memory come from general rules; each rule is measured at sizes that double, in instructions, in blocks and in peak memory
level: functional
covers: [FR-COMP-047]
status: automated
automated_in:
  - tests/cases/adts/two_values_of_two_types_a_choice_gives_together_are_each_asked_of_its_own.ridgun
  - tests/runtime/run-points.sh
  - tests/runtime/run-growth.sh
  - tests/runtime/run-lowering-size.sh
  - tests/runtime/run-instruction-counts.sh
  - tests/runtime/run-repeated-steps.sh
  - tests/runtime/run-processors.sh
  - tests/runtime/run-ranges.sh
  - tests/runtime/run-rules.sh
  - tests/runtime/rules.txt
  - tests/peaks.sh
  - tests/selfbuild.sh
  - tests/runtime/run-memory-of-texts.sh
  - tests/runtime/run-lint.sh
  - tests/runtime/run-design-form.sh
  - src/test/ridgun/test optimiser.ridgun
  - src/test/ridgun/test laid words.ridgun
  - tests/cases/records/one_record_made_of_two_let_go_gives_back_every_block_at_two_sizes.ridgun
---
# TS-COMP-047 — Speed and memory come from general rules

Each guarantee of FR-COMP-047 has a check that runs at sizes that double and bounds how its cost grows. The optimizations themselves are in `docs/compiler/design/16-optimizations.md`. TS-COMP-079 to TS-COMP-081 hold the parts that have a document of their own (the items of a list, among others).

## Preconditions / fixtures
- `bin/ridgunc`, `opt`, `llc`, `ld` and python3. The groups of `tests/runtime` run from the root of the repository; the cases of `tests/cases` by `./bin/ridgunc run tests/run.ridgun <group>`, each on every back end.
- Instructions are counted by the processor (`tests/runtime/counted.py`), the peak by the kernel for the compiler and from the tables of pages for a small program (`tests/runtime/peak.py`: the kernel gives such a one the peak of the process that starts it), and both are judged by one rule (`tests/runtime/growth.sh`): the step from 2n to 4n is under 2.4 times that from n to 2n.
- Point 13, the peak: `tests/peaks.sh` holds each form of `run-points.sh` against the same form built by the compiler installed, before a version is installed; one KB more fails.
- Point 11, the compiler building itself: `tests/selfbuild.sh` holds its instructions, time and peak, up to what it hands to LLVM, against those of the compiler installed, before a version is installed.
- Blocks and counts are seen by a copy of the runtime that counts at the one place a block is made and at the two where a count moves (`run-points.sh`). Why not instructions: a block taken and given back each round grows as the rounds do, and passes any rule of growth.
- A unit of a rule of stage 8 is asked to fail with its rule left out (`run-rules.sh`): one that holds either way says nothing. Each rule has it: rules.txt lists them, a rule a sentence, with the way it is left out and the checks that fail then.

## Expected results (map to acceptance criteria)
| AC | Where | What holds |
|---|---|---|
| AC-1 | `run-points.sh`, `turning`; `perf/tail_calls_of_any_number_of_parameters_keep_no_frame` | Two functions of 40 parameters that call each other last: the peak and the blocks are the same at 4 times the rounds; 3 000 000 rounds in 30 MB on each target. |
| AC-2 | `run-points.sh`, `list_*` and `text_*`; `run-growth.sh`, a list made longer in eight forms | A list and a text grown as an argument that is not last, inside a constructor and bound to a name: the instructions grow as the rounds, the peak as the result. |
| AC-3 | `run-points.sh`, `parts_taken`, `bag_again`, `pair_again`, `shape_again`; `perf/rebuilt_cons_pattern_is_the_matched_list` for a list | No round makes a block or moves a count: a value made again of all its parts is that value, and one made of others lies in its memory. |
| AC-4 | `run-points.sh`, `captured` | A lambda that captures two locals, given to a function of the user: at most a tenth over the round written by hand, both back ends. |
| AC-5 | `run-points.sh`, `read_through` | A list read through a name in a function: no count moves. |
| AC-6 | `run-lint.sh`; `run-design-form.sh` | No condition on the text of a name after the checker. |
| AC-7 | `run-points.sh`, `wide` | Two functions of 12 parameters and 40 locals that call each other last, read a field and give the record to a small function: no block, no count, the same peak. |
| AC-8 | `run-growth.sh`; `run-lowering-size.sh`; the step of the gate where the compiler builds itself | Each stage and the text handed to LLVM grow as the program; what LLVM takes is held to what it was. |
| AC-9 | this table | Points 1 to 7, 9, 14 and 16, and of point 17 the values some ways compute: `run-points.sh`; point 15: `run-processors.sh`. |
| AC-10 | `perf/a_million_*`; `run-memory-of-texts.sh` | Each inside its bound of bytes. |
| AC-11 | `run-repeated-steps.sh`; `run-points.sh`, `step_*`; `perf/a_step_written_another_way_costs_the_same` | Each way of writing a step is one loop, or `ridgunc steps` says why not; the ways are within three tenths of each other; an expression over 40 tensors of two types and a step of 300 statements too. |
| AC-12 | `run-processors.sh`; `run-ranges.sh` | The bars of the requirement on 1, 2, 4 and 8 processors. Under a load from outside a guard alone, which is no bar of the requirement. |
| AC-13 | `run-points.sh`, `elements_seen`, `tables_seen`, `lines_seen`; `tensors/a_write_of_every_element_of_a_matrix_is_seen_by_every_holder` | An element, a row, a column and every element written in a function are seen by a second name, and no round makes a block. |
| AC-14 | TS-COMP-079 | The items of a list at its last use. |
| AC-15 | `perf/one_computation_written_as_calls_a_pipe_names_and_lines_costs_the_same`; `parallel/lines_that_need_each_other_and_lines_below_alternatives_start_no_thread` | One computation written five ways costs the same and starts no thread. |
| AC-16 | `perf/values_below_the_alternatives_cost_what_they_cost_written_inside_them`; `run-points.sh`, `lines_after`; `src/test/ridgun/test named passes.ridgun` | Values below the alternatives cost what they cost written inside them. Values some ways compute and a later choice asks for are written once for each way in code that repeats, and no more than 5 in 100 over the ways written by hand; the rules of the copies are asked one by one. |

## The order of what a table is kept by (FINDINGS E1032)
- `src/test/ridgun/test ordered.ridgun` → the order of places, labels, atoms, heads and literals: two of each kind that differ in one thing alone, for each thing the kind holds; they are one key exactly when they are equal, and all stand in one line (result, errors, neighbours, targets).

## Rounds that go by more than one, and values chosen from two (FINDINGS E648, E649)
- `tests/cases/tensors/a_round_that_goes_by_three_or_four_gives_what_each_step_gives.ridgun` → points 1 and 2: the way in whole steps, with a part of a step left, and none; `<`, `<=` and `!=`; up and down; a read with a test of its own; a number that leaves the words.
- `tests/cases/tensors/a_round_by_three_that_goes_past_its_tensor_stops_at_the_step_that_does.ridgun` → the round as it is, when a place is outside: every step before the one that stops is done.
- `tests/cases/perf/bytes_unpacked_by_threes_cost_their_reads_shifts_and_writes.ridgun` → the time, against a counted sum.
- `tests/cases/perf/a_walk_of_two_trees_that_picks_a_part_of_one_costs_no_count.ridgun` and `tests/cases/functions/a_value_chosen_from_two_is_whole_whoever_holds_each.ridgun` → point 7: a value that is one of two lent values is lent, and is whole when one of the two is held.
- `src/test/ridgun/test laid words.ridgun` (e115 to e124) → the ends of a number through each operation, by value.

## What a type writes of a tensor is not asked at run (points 1 and 14, FINDINGS E513, 2026-12-22)
- `tensors/a_table_read_at_bytes_stops_only_where_an_index_can_leave_it` → a table of 256 read at bytes, one of 16 stopped at the first byte outside it (result, errors, targets).
- `tensors/a_tensor_read_at_fewer_places_than_its_type_writes_gives_a_part` → a row and an element of a table, and a tensor of no rank written (result, neighbours, targets).
- `perf/a_table_of_bytes_read_at_a_byte_asks_nothing`, with its line in `run-instruction-counts.sh` → the instructions of a turn (speed, memory).
- `src/test/ridgun/test laid words.ridgun`, e92, e97, e125 to e128 → the header is not read, no index inside its axis is checked, and M says the sizes.
