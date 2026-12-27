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
| AC-9 | the gate lists, for each of points 1 to 7 and 14 to 16, a case at two sizes that names this requirement | — | none missing |
| AC-10 | `tests/cases/perf/a_million_*` and `tests/runtime/run-memory-of-texts.sh` (they exist) | as written | each inside its bound of bytes; nothing left by the cases that make and drop |
| AC-11 | `a_step_on_tensors_costs_the_same_however_it_is_written` (six ways of writing); `a_wide_expression_and_a_long_step_are_one_loop` (40 tensors of two types; 300 statements) | 1 000 and 100 000 rounds | a round of every way within 1.3 times the fastest; the same peak memory at both sizes; a line of `ridgunc steps` for each |
| AC-12 | `parallel_lines_and_a_parallel_map_run_in_parallel_at_every_size` (pieces of 100 ms: two `\|\|` lines, `\|\|map` over 2, 4, 64); `a_parallel_map_of_small_pieces_is_not_slower` (4 and 100 000 elements) | as written; at least 4 free processors | 1.5 times one call; 1.1 times `map` plus 1 ms; the results of `map`; memory by processor, not by piece |
| AC-13 | `every_write_to_a_tensor_is_seen_by_every_holder` (one, two, three dimensions; an element, a row, a column, every element) | — | the second name and the caller read the new values; no block reserved by a write whose elements need only their own place |

What the installed compiler (1.1.68) does with these today, checked on 2026-12-13: two `||` lines of
`fib 36` take 365 ms against 183 ms for one call, and `||map` over 4 elements takes the time of
`map` (AC-12); a write of every element with two indexes is not seen by a second name or by the
caller (AC-13); a step written under alternatives gets no line from `ridgunc steps`, and an
expression of tensors of two types is refused at 21 (AC-11).

## Ranges of parallel work (point 15; design 16 R15; FINDINGS E951, E952)
- `tests/runtime/run-ranges.sh` → the ranges of the runtime with no compiler and no program between: every place once at every length, at the last places where two threads meet, in ranges three deep and where places wait for later ones; the last thread to sleep held between its two readings; a value that several places hold and let go at one moment goes once, one of a single holder that had two goes once, when both have let go, apart and with either thread held between the reading of the count and its step while the other lets go; a worker held as it goes to sleep, before and after nobody looks, has a range offered then, 50 rounds each; the thread that ends the last take held as soon as the take is off the list, while the range is ended and its page closed to reading; the word of the processors free above zero while the thread of a range looks at its end, on two processors, and the rest given back by the taker then; a worker called and held before it looks, and another called once the time of an answer has passed; a worker held as it ends, after its last step and before it, while places that wait for each other need one thread more than all the others; two workers held once both have read that one worker is too many, of which one ends; a range offered as a worker goes to sleep, and a worker that ends, with ten seconds to answer a call, on which no wait may hang. The parts R8 to R15 run again, each on a runtime with what it is there for left out, and fail; what a range costs when nobody comes, said.
- `tests/runtime/run-range-rows.sh` → R1 to R3: what the verifier of held ranges takes for granted of `range offered`, `part taken`, `rest given back` and `range ended`.
- `tests/runtime/run-processors.sh` → AC-12: light pieces nothing weighs, by the two bars; pieces that cost after light ones; eight pieces that sleep, and `||` lines that wait for a later one, on one processor; how many ranges a `||map` offers when no processor is free; the reads of the word that says somebody is free, as many after `opt` as before.
- `tests/cases/parallel/lines_that_wait_for_what_a_later_line_sends_all_end.ridgun` → a piece may wait for another of the same form, on a target that has threads.
- `tests/cases/parallel/on_one_thread_the_pieces_of_a_parallel_map_that_sleep_do_so_one_after_the_other.ridgun` → on a target of one thread the form is the sequential form: no piece begins on top of one that sleeps.
- `src/test/ridgun/test owning.ridgun`, `offered judged`, `parts judged` and `part held judged` → the walk that proves each place of a range on offer done once.
- `src/test/ridgun/test owning.ridgun`, `handles judged` and `keepers judged` → a range offered is ended on every way, once, by the function that offered it; its handle is read after that by nothing, and kept in no value.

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
