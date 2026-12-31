---
id: TS-COMP-011
title: The optimizations of calls, tail calls, borrowed and moved values, texts and the allocator keep the results and stay inside their time and memory bounds
level: functional
covers: [FR-COMP-011, FR-COMP-004]
status: automated
automated_in:
  - tests/cases/functions/a_function_value_of_an_arity_no_function_has_is_called_last.ridgun
  - tests/cases/variables/names_changed_inside_choices_one_inside_another_hold_after_them_what_the_way_taken_gave.ridgun
  - tests/cases/parallel/a_quota_counts_what_the_pieces_of_its_body_ask_on_every_thread.ridgun
  - tests/cases/numbers/a_real_of_many_digits_is_read_whole_in_a_time_that_grows_as_they_do.ridgun
  - tests/runtime/run-texts.sh
  - src/test/ridgun/test llvm codegen.ridgun
  - src/test/ridgun/test parallel and tensors.ridgun
  - tests/cases/functions/borrowed_pattern_parameters.ridgun
  - tests/cases/functions/function_of_one_parameter_given_two_arguments.ridgun
  - tests/cases/functions/function_value_given_more_arguments_in_a_long_loop.ridgun
  - tests/cases/functions/function_value_of_one_parameter_given_more_arguments.ridgun
  - tests/cases/functions/function_value_of_two_parameters_given_three_arguments_gives_the_third_to_its_result.ridgun
  - tests/cases/functions/mutual_tail_calls_3m.ridgun
  - tests/cases/functions/mutual_tail_calls_with_ten_parameters.ridgun
  - tests/cases/functions/tail_call_100m.ridgun
  - tests/cases/functions/tail_call_to_pattern_parameter_function.ridgun
  - tests/cases/lists/function_that_reads_a_list_leaves_it_to_its_caller.ridgun
  - tests/cases/lists/record_fields_stay_intact_when_a_field_is_taken.ridgun
  - tests/cases/names/long_name_wrong_in_the_middle_fails.ridgun
  - tests/cases/names/long_names_that_differ_in_the_middle_are_each_their_own.ridgun
  - tests/cases/numbers/real_as_text_and_as_bits_is_exact.ridgun
  - tests/cases/numbers/real_to_bits_of_an_int_fails.ridgun
  - tests/cases/perf/a_text_grown_by_plus_in_a_tail_call_takes_linear_time.ridgun
  - tests/cases/perf/append_through_borrowing_callee.ridgun
  - tests/cases/perf/calls_with_eight_or_more_parameters_cost_like_seven.ridgun
  - tests/cases/perf/field_reads_and_small_calls.ridgun
  - tests/cases/perf/list_append_and_prepend.ridgun
  - tests/cases/perf/list_in_a_rebuilt_record_is_not_copied.ridgun
  - tests/cases/perf/list_taken_out_of_a_pair_grows_in_place.ridgun
  - tests/cases/perf/a_value_made_again_from_its_parts_keeps_its_list_growing_in_place.ridgun
  - tests/cases/perf/a_branch_that_calls_its_own_function_keeps_its_list_growing_in_place.ridgun
  - tests/cases/variables/a_name_mentioned_again_further_out_in_one_expression_keeps_its_value.ridgun
  - tests/cases/perf/a_list_given_to_a_new_name_grows_in_place.ridgun
  - tests/cases/perf/a_list_grown_by_a_function_value_that_holds_a_name_grows_in_place.ridgun
  - tests/cases/parallel/two_hundred_thousand_ranges_of_eight_small_pieces_call_the_system_only_to_wake_a_thread.ridgun
  - tests/cases/agents/a_list_given_to_a_new_name_grows_in_place_in_an_agent.ridgun
  - tests/cases/agents/the_state_of_an_agent_grows_in_place.ridgun
  - tests/cases/agents/the_state_of_an_agent_made_by_a_generic_function_grows_in_place.ridgun
  - tests/cases/perf/many_small_records_cost_the_same_in_each_round.ridgun
  - tests/cases/perf/reading_a_list_and_writing_a_real_cost_little.ridgun
  - tests/cases/perf/rebuilt_cons_pattern_is_the_matched_list.ridgun
  - tests/cases/perf/small_lists_made_and_dropped_cost_little.ridgun
  - tests/cases/perf/state_chain_in_lets_is_linear.ridgun
  - tests/cases/perf/string_append_in_tail_call.ridgun
  - tests/cases/perf/text_length_and_literal_comparison_cost_like_a_count.ridgun
  - tests/cases/perf/two_texts_compared_and_a_text_field_cost_like_a_count.ridgun
  - tests/cases/records/field_name_also_a_function.ridgun
  - tests/cases/records/pair_discard_keeps_original.ridgun
  - tests/cases/runtime/live_values_among_garbage_do_not_keep_the_memory.ridgun
  - tests/cases/runtime/region_quota_counts_the_bytes_of_its_body.ridgun
  - tests/cases/strings/a_text_made_in_any_way_is_compared_with_one_written.ridgun
  - tests/cases/strings/text_compared_with_a_literal.ridgun
  - tests/cases/strings/texts_compared_and_fields_read_where_they_are.ridgun
  - tests/cases/variables/value_given_away_at_its_last_mention_is_still_the_callers.ridgun
  - tests/cases/strings/a_text_written_in_the_program_is_compared_at_every_length_and_place.ridgun
---
# TS-COMP-011 — Optimizations keep results, time and memory

## Preconditions / fixtures
- The compiler `bin/ridgunc` is built (or `RIDGUNC` names another build).
- The LLVM tools (`opt`, `llc`) and `ld` are installed. The runner builds each case for LLVM and for the pure x86-64 encoder (`--target x86_64-elf`).
- Run the groups: `sh tests/run-groups.sh functions lists names numbers perf records runtime strings variables`.
- Run the same cases for WebAssembly: `FLAGS=--wasm sh tests/run-groups.sh functions lists names numbers perf records runtime strings variables`.
- Do not run the groups under `nice`, and run them on a machine that is not loaded: 11 cases have a time limit (`max-ms`) and 5 more compare two times inside the program.
- The runner checks `max-ms` on LLVM only. It checks `max-rss-mb` on both native builds.
- Every build uses `--strict`, but `long_name_wrong_in_the_middle_fails.ridgun`, which carries `-- no-strict`.
- Level: most cases check printed results; 13 files are in `tests/cases/perf/` and are bounds of time or memory. The three `_fails` cases expect a build error.

## Steps / inputs
Tail calls:

| Test file | What it checks |
|---|---|
| `tests/cases/functions/mutual_tail_calls_3m.ridgun` | Tail calls between different functions reuse the frame: a pair that passes a fresh tuple and a pair of unit functions run 3 000 000 rounds, and a ring of three functions runs 1 000 000 turns, inside 64 MB and 15 s. |
| `tests/cases/functions/mutual_tail_calls_with_ten_parameters.ridgun` | Two functions of ten parameters that call each other in tail position run 3 000 000 rounds inside 64 MB, on every back end. |
| `tests/cases/functions/tail_call_to_pattern_parameter_function.ridgun` | A loop that passes a fresh tuple to a function that only matches it and calls the loop back in tail position runs 40 000 rounds inside 64 MB and 5 s (regression of OPT-018). |

Borrowed parameters, field reads and small calls:

| Test file | What it checks |
|---|---|
| `tests/cases/functions/borrowed_pattern_parameters.ridgun` | A function that only matches a parameter with a pattern takes it borrowed. The results are the same with a local, a temporary, the same record twice, a constructor of several variants, a tuple, a string and a list. No block leaks after 300 rounds. |
| `tests/cases/perf/field_reads_and_small_calls.ridgun` | 10 000 000 field reads, 10 000 000 calls of a small function that matches its record parameter, and 10 000 000 turns of an empty self tail call end within 400 ms. |
| `tests/cases/records/field_name_also_a_function.ridgun` | A function of the program named like a record field wins over the accessor, also when the call is a direct field read (OPT-016). |
| `tests/cases/perf/append_through_borrowing_callee.ridgun` | A loop that appends to its list through a callee that borrows a tuple parameter stays linear (2 s, 64 MB). A local given to a borrowed and to an owned parameter of one call is read correctly. |
| `tests/cases/lists/function_that_reads_a_list_leaves_it_to_its_caller.ridgun` | A function that takes a list apart with a pattern reads the list of its caller. The caller has its list whole after the call. A million calls keep the memory of one (64 MB). |
| `tests/cases/perf/reading_a_list_and_writing_a_real_cost_little.ridgun` | A loop that takes the first element of a list through a function costs at most 5 times a loop that only counts, plus 40 ms. 20 000 Reals written as text and read back are the same Reals (8 s, 64 MB). |
| `tests/cases/perf/calls_with_eight_or_more_parameters_cost_like_seven.ridgun` | A turn of a self tail call, and of two functions that call each other, with 8, 12 and 16 parameters costs at most 4 times a turn with 7 parameters, plus 30 ms. |
| `tests/cases/perf/tail_calls_of_any_number_of_parameters_keep_no_frame.ridgun` | Two functions of 20 parameters, and two of 40, calling each other at their end 3 000 000 times stay under 30 MB (no limit of arguments since 1.1.31, ADR-0032 rule 6). |
| `tests/cases/perf/a_frame_of_many_values_and_many_tail_calls_give_the_same_answers.ridgun` | A function of 60 values with one tail call (written out) and one with four tail-call sites (through the runtime) give the same answers, within 6 s for 1 000 000 turns each. |

Values that move at their last use:

| Test file | What it checks |
|---|---|
| `tests/cases/perf/rebuilt_cons_pattern_is_the_matched_list.ridgun` | A clause that rebuilds the list its cons pattern took apart reuses the matched list: 100 000 elements within 1 s and 256 MB. Heads in a guard, two heads, a cons inside a tuple and a name bound again keep their results (OPT-021). |
| `tests/cases/perf/list_in_a_rebuilt_record_is_not_copied.ridgun` | A list in a field of a record that is rebuilt at each step grows without a copy: 200 000 steps within 1.5 s and 256 MB (OPT-022). |
| `tests/cases/lists/record_fields_stay_intact_when_a_field_is_taken.ridgun` | A field moves out of a record only when nothing else sees the record. The record of the caller, a second name, a later read of the same field and a branch that returns the record whole keep their values. |
| `tests/cases/perf/list_taken_out_of_a_pair_grows_in_place.ridgun` | A list taken out of a constructor or a tuple in the parameters and put back longer grows in place: 200 000 steps of four forms within 3 s and 200 MB. |
| `tests/cases/perf/a_value_made_again_from_its_parts_keeps_its_list_growing_in_place.ridgun` | A step that makes a value again (a constructor or a tuple from the parts of its parameter, `r with f = v` in a helper or in the loop) and a step that grows the list in it, in one expression; and a part given back by a helper and grown by its caller: 200 000 rounds of each form in 3 s and 200 MB. Three forms were quadratic up to 1.1.68.34 (FINDINGS B39); the other two keep their neighbours. |
| `tests/cases/perf/a_branch_that_calls_its_own_function_keeps_its_list_growing_in_place.ridgun` | Alternatives whose branch calls its own function, with a condition that may fail and fall to the next branch: 100 000 rounds of two steps in 3 s and 200 MB, and the branch after a failed condition gets the values whole. Quadratic up to 1.1.68.35 (FINDINGS B41). |
| `tests/cases/variables/a_name_mentioned_again_further_out_in_one_expression_keeps_its_value.ridgun` | A name given to a call nested in another, to a tuple, to both sides of `::`, to a guard inside a guard and to `|| e -> name` lines, and mentioned again further out, keeps its value: the moves count each mention once (FINDINGS B38). |
| `tests/cases/perf/a_list_given_to_a_new_name_grows_in_place.ridgun` | A list given to a new name at its one mention grows in place: 200 000 steps of four forms (a tuple taken apart from an inlined call and from a call, a `mut` binding, a `let` of the name) end in 3 s and 60 MB; up to 1.1.63 each step copied the list (FINDINGS B30). Aspects: speed, memory, result. Not covered: a name given to a new name inside a `where` binding. |
| `tests/cases/agents/a_list_given_to_a_new_name_grows_in_place_in_an_agent.ridgun` | The same four forms in the function an agent runs: three asks of 100 000 steps each end in 3 s (up to 1.1.63 about 63 s, FINDINGS B30). Aspects: context, speed, result. The state of the agent itself: `agents/the_state_of_an_agent_grows_in_place.ridgun`. |
| `tests/cases/agents/the_state_of_an_agent_grows_in_place.ridgun` | The state of a stateful agent goes to its step at its last mention and the step grows it in place: 80 000 asks to an agent whose light step puts the message at the end of its list, and 80 000 to one whose heavy step does it as a job on another thread, end in 3 s and 60 MB (1.1.64: 8.3 s; 1.1.65: 0.62 s on LLVM, FINDINGS B31). Aspects: speed, memory, context (a program with agents, both strategies), result. Not covered: a step the build cannot see (a lambda, a function passed as a value), whose old state is still held for the run-time rule (FINDINGS B31, mode 2). |
| `tests/cases/agents/the_state_of_an_agent_made_by_a_generic_function_grows_in_place.ridgun` | The state of an agent made by a generic function from the step it is given, a named step and a lambda, grows in place: 80 000 asks to each in 3 s (1.1.66: 7.1 s, the old state cloned for the run-time rule, FINDINGS B31). Aspects: speed, memory, result. |
| `tests/cases/variables/value_given_away_at_its_last_mention_is_still_the_callers.ridgun` | A callee that makes its list longer does not change the value the caller holds. Names mentioned in a condition and in branches, and guards that all fail, give the right values. |
| `tests/cases/perf/state_chain_in_lets_is_linear.ridgun` | A state passed through a chain of `let`s grows its list in place: 32 000 steps within 2 s (OPT-023). |
| `tests/cases/perf/string_append_in_tail_call.ridgun` | A `String` built with `acc + x` in a self tail call is linear (3 s, 64 MB). A `String` that is shared is never changed. Freed buffers are used again (OPT-020). |

Texts and Reals:

| Test file | What it checks |
|---|---|
| `tests/cases/perf/text_length_and_literal_comparison_cost_like_a_count.ridgun` | A loop that asks the length of a text, and one that compares a text with a literal, cost at most 3 times a loop that only counts, plus 30 ms, inside 64 MB. |
| `tests/cases/perf/two_texts_compared_and_a_text_field_cost_like_a_count.ridgun` | A loop that compares two texts and one that asks the length of a text field cost at most 5 times a count plus 30 ms; one that compares the field with a literal, 8 times; inside 64 MB. |
| `tests/cases/strings/a_text_made_in_any_way_is_compared_with_one_written.ridgun` | A text of 17 bytes made in eight ways (a part of another, joined, grown, written of a value, read from a file, kept in a list, chosen between two) is the one written in the program; changed in its last byte or cut before it, it is not. Aspects: result, context, neighbours (FINDINGS E1012) |
| `tests/cases/strings/text_compared_with_a_literal.ridgun` | A local compared with a text literal gives the same answers as two texts compared, for `==` and `!=`, on either side, with empty, multi-line and multi-byte literals. The text is whole afterwards. |
| `tests/cases/strings/texts_compared_and_fields_read_where_they_are.ridgun` | Two locals compared give the same answers for texts, numbers, flags, lists and records. A text field compared and measured gives the usual answers. The values are whole afterwards. |
| `tests/cases/numbers/real_as_text_and_as_bits_is_exact.ridgun` | `real to str` gives the shortest decimal that reads back to the same Real. `str to real` gives the nearest Real. `real to bits` and `real from bits` give and take the 64 bits. |
| `tests/cases/numbers/real_to_bits_of_an_int_fails.ridgun` | `real to bits` of an Int stops the build with the types. |

Function values and names:

| Test file | What it checks |
|---|---|
| `tests/cases/functions/function_value_of_one_parameter_given_more_arguments.ridgun` | A function of one parameter held in a variable and called with more arguments takes the first; the function it gives takes the rest. |
| `tests/cases/functions/function_value_given_more_arguments_in_a_long_loop.ridgun` | 300 000 such calls keep the memory of one call (64 MB) and end within 3 s. |
| `tests/cases/functions/function_value_of_two_parameters_given_three_arguments_gives_the_third_to_its_result.ridgun` | A function of two parameters held in a variable and called with three arguments gives the third to the function it gives back (ASSUMPTIONS A131; up to stage 6 of os2/warp it stopped the build, FINDINGS E282). |
| `tests/cases/names/long_names_that_differ_in_the_middle_are_each_their_own.ridgun` | Names that differ only in the middle, or in one character, are each their own: functions, types, constructors, fields and variables. |
| `tests/cases/names/long_name_wrong_in_the_middle_fails.ridgun` | A call of an undeclared long name stops the build, also when its first 24 and last 24 characters are those of a declared name. |

The allocator:

| Test file | What it checks |
|---|---|
| `tests/cases/perf/many_small_records_cost_the_same_in_each_round.ridgun` | Work on a list of 20 000 small records costs for a record at most 3 times the cost with 1 000 records, plus 60 ms, round after round, inside 250 MB. |
| `tests/cases/perf/small_lists_made_and_dropped_cost_little.ridgun` | A list of 100 small records made, read and dropped 20 000 times costs for a record no more than a list of 2 000 does, plus a half and 60 ms. The memory does not grow with the rounds (60 MB). |
| `tests/cases/runtime/live_values_among_garbage_do_not_keep_the_memory.ridgun` | A program that makes 10 000 records in each of 300 rounds and keeps 50 of each round ends with its 15 000 records inside 150 MB. |
| `tests/cases/runtime/region_quota_counts_the_bytes_of_its_body.ridgun` | `with region` counts the bytes its body asks for: a body too large gives `QuotaExceeded`, a small body gives its value, and a region inside a region counts for both. |

The unit suites (run by `bin/stable test`):

| Test file | What it checks |
|---|---|
| `src/test/ridgun/test parallel and tensors.ridgun` | Section "FR-COMP-011": `Tensor[U64 * 160000 * 16]` is made in less than 200 ms and keeps a write to its first and to its last element; a function that returns `Int` and writes an element of its tensor parameter changes the tensor of the caller, also through `map f in z_(i,)`. Section "Speed & Zero-Leak Benchmarks": 2 000 rounds of `blamka p16` on one row take less than 500 ms and leave no live block. |
| `src/test/ridgun/test llvm codegen.ridgun` | The LLVM IR of single instructions has the fast paths (`__rg_fast_bin_op`, the slot routines, `__rg_str_char_at_fast`, the row and column routines of the builtins 92 to 95, `__rg_fast_einsum`), the register calling convention of OPT-013 (`@__rg_fn_7_reg`, `tailcc`), and the tail calls of OPT-019. `llc` accepts a whole module. A function that returns `()` and writes its tensor parameter changes the tensor of the caller. A self tail call of 50 000 rounds; `map`, `filter` and `fold` with a named function and with a lambda give the same (OPT-014). The list of LLVM tools the build asks for is the list its script runs. |

## Expected results (map to acceptance criteria)
- FR-COMP-011 AC-1 → not proven by an automated test of this TS. It is a criterion about a document (`docs/etc/compiler_optimizations.md`).
- FR-COMP-011 AC-2 → partly: `test parallel and tensors.ridgun` allocates `Tensor[U64 * 160000 * 16]` and asserts less than 200 ms (the criterion says 50 ms); a function that returns `Int` keeps its write in the caller. `test llvm codegen.ridgun` proves the same for a function that returns `()`. The time of the change inside the function is not measured.
- FR-COMP-011 AC-3 → partly: `test parallel and tensors.ridgun` asserts 2 000 rounds of the BlaMka permutation in less than 500 ms. No test has 600 000 rounds of `sha256 raw` (that builtin left the compiler in 1.0.56). The Argon2id run under 1 100 ms is in `test lib and plugins.ridgun` (section 9), which does not carry the marker of this TS.
- FR-COMP-011 AC-4 → `field_reads_and_small_calls.ridgun` (`max-ms: 400`, on LLVM) and `borrowed_pattern_parameters.ridgun` (same results, no leaked blocks).
- FR-COMP-011 AC-5 → `rebuilt_cons_pattern_is_the_matched_list.ridgun` (`max-ms: 1000`, `max-rss-mb: 256`). Partly for "on every backend": the runner checks the time on LLVM only; it checks the output and the memory on the x86-64 encoder too.
- FR-COMP-011 AC-6 → `list_in_a_rebuilt_record_is_not_copied.ridgun` (`max-ms: 1500`, `max-rss-mb: 256`) and `record_fields_stay_intact_when_a_field_is_taken.ridgun`. Partly for "on every backend", for the same reason as AC-5.
- FR-COMP-004 AC-1 → not proven by an automated test of this TS.
- FR-COMP-004 AC-2 → not proven by an automated test of this TS. The bootstrap runs in the gate (`tests/gate.sh`), not in a case.
- FR-COMP-004 AC-3 → not proven by an automated test of this TS.
- FR-COMP-004 AC-4 → not proven by an automated test of this TS. The runner builds every case for LLVM and for `--target x86_64-elf`; no case of this TS is built for ARM64.
- FR-COMP-004 AC-5 → `mutual_tail_calls_3m.ridgun` (`max-rss-mb: 64`, LLVM and x86-64). `mutual_tail_calls_with_ten_parameters.ridgun` and `tail_call_to_pattern_parameter_function.ridgun` prove the same rule for ten parameters and for a callee with a borrowed parameter.
- beyond the criteria → these tests prove points of the statements, or reports of users, that no criterion states:
  - FR-COMP-011 statement point 7 (OPT-016, OPT-018): `field_name_also_a_function.ridgun`, `append_through_borrowing_callee.ridgun`, `function_that_reads_a_list_leaves_it_to_its_caller.ridgun`, `reading_a_list_and_writing_a_real_cost_little.ridgun`.
  - OPT-020 and OPT-023 of `docs/etc/compiler_optimizations.md`, which FR-COMP-011 does not list: `string_append_in_tail_call.ridgun`, `state_chain_in_lets_is_linear.ridgun`.
  - A value moves at its last mention only when the name is the one holder (`docs/compiler/FINDINGS.md` B26): `list_taken_out_of_a_pair_grows_in_place.ridgun`, `value_given_away_at_its_last_mention_is_still_the_callers.ridgun`.
  - Calls with 8 or more parameters (FR-COMP-004 statement point 3 gives a limit of 8 for LLVM; the cases show the frame is reused above it): `calls_with_eight_or_more_parameters_cost_like_seven.ridgun`, `mutual_tail_calls_with_ten_parameters.ridgun`.
  - Texts compared and measured where they are (Vonkeep item 14): `text_length_and_literal_comparison_cost_like_a_count.ridgun`, `two_texts_compared_and_a_text_field_cost_like_a_count.ridgun`, `text_compared_with_a_literal.ridgun`, `texts_compared_and_fields_read_where_they_are.ridgun`.
  - The exact text and the bits of a Real (Vonkeep item 7): `real_as_text_and_as_bits_is_exact.ridgun`, `real_to_bits_of_an_int_fails.ridgun`. These are a language feature, not an optimization; no requirement states them.
  - Function values given more arguments (`docs/compiler/FINDINGS.md` A12): the three `function_value_...` cases. No requirement states the rule.
  - The table of names of the compiler (1.0.80, `docs/compiler/FINDINGS.md` B12): `long_names_that_differ_in_the_middle_are_each_their_own.ridgun`, `long_name_wrong_in_the_middle_fails.ridgun`. No requirement states the rule.
  - The allocator of 1.0.74 (Vonkeep item 15): `many_small_records_cost_the_same_in_each_round.ridgun`, `small_lists_made_and_dropped_cost_little.ridgun`, `live_values_among_garbage_do_not_keep_the_memory.ridgun`.
  - `with region` counts bytes (its `source:` line names FR-COMP-002, which has no criterion for regions): `region_quota_counts_the_bytes_of_its_body.ridgun`.

## Not covered here (to avoid duplication)
- see TS-COMP-009 for the allocator with several threads (`values_made_by_agents_are_freed_by_the_caller.ridgun`).
- see TS-COMP-020 and TS-COMP-022 for the creation and the cost of tensors and bytes; TS-COMP-031 for element-wise expressions as one loop; TS-COMP-034 for processor operations.
- see TS-COMP-021 for the time of `sort by`, and TS-COMP-024 for the prelude helpers that are linear and for an item put back that is not a copy.
- see TS-COMP-027 for conversions between `Int` and `Real`, and TS-COMP-016 for `str to int`.
- see TS-COMP-005 and TS-COMP-007 for the other rules of names.
- see TS-COMP-001 for `map`, `filter` and `fold` (OPT-014 is asserted once in `test llvm codegen.ridgun`).
- The tensor points of FR-COMP-011 (statement points 2 to 6, OPT-004 to OPT-014) are not in this TS.

## Tests that got the marker on 2026-11-25
These files proved a criterion of this TS, or a point of its requirement, and carried no marker. They carry `@tests TS-COMP-011` now and are in `automated_in`. What each one proves, as it was written when the list was made:

- `tests/cases/records/pair_discard_keeps_original.ridgun` → it names FR-COMP-011; it proves that a value is released once (a part of a pair discarded with `_`); no criterion states it.
- `tests/cases/functions/tail_call_100m.ridgun` → FR-COMP-004 statement point 3 (a self tail call in constant memory); AC-5 states only calls between functions.
- `src/test/ridgun/test parallel and tensors.ridgun` → FR-COMP-011 AC-2 and AC-3, partly. It carries `@implements FR-COMP-011`; the line `@tests TS-COMP-011` was added on 2026-11-25.
- `src/test/ridgun/test llvm codegen.ridgun` → FR-COMP-011 AC-2, partly, and beyond the criteria: points of the Statement of FR-COMP-011 (OPT-008, OPT-011, OPT-013, OPT-014) and OPT-019. It carries `@implements FR-COMP-004`, `FR-COMP-010` and `FR-COMP-011`; the line `@tests TS-COMP-011` was added on 2026-11-25.
- `tests/cases/perf/list_append_and_prepend.ridgun` → a list built at either end is linear; a proposal, and its `source:` line names no requirement.
- `tests/cases/functions/function_of_one_parameter_given_two_arguments.ridgun` → the same rule as the `function_value_...` cases of this TS (`adder 5 10`); it names no requirement.

## Short parallel ranges (FINDINGS E650)
- `tests/cases/parallel/short_ranges_end_whether_the_workers_sleep_look_or_run.ridgun` → thirteen thousand ranges of one to nine pieces give what `map` gives and all end, met by workers asleep, looking for work and running; two long lines run at once with every worker asleep.
- `tests/cases/parallel/two_hundred_thousand_ranges_of_eight_small_pieces_call_the_system_only_to_wake_a_thread.ridgun` → 200 000 ranges of eight pieces that do nearly nothing give the sum of the serial map in at most 330 ms (E705): the end of a piece calls the system only for a waiter that was counted.

## Joined lists (FINDINGS E734)
- `tests/cases/lists/a_chain_of_joins_of_any_shape_keeps_the_order_of_its_items.ridgun` → a chain of `::` from the left, from the right, of two chains, before and after a list, and read again by something else, gives its items in the order written, on the three targets.
- `test optimiser.ridgun` e264 to e266 → the lists of such a chain are written once, as one list, and one read elsewhere is not written again in the next.
- `tests/runtime/run-lowering-size.sh`, "a chain of ::" and "a call nested deep" → the peak of the compiler grows as the chain, on both back ends.
