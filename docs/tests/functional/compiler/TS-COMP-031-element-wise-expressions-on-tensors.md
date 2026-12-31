---
id: TS-COMP-031
title: An element-wise expression on tensors gives the value of its operators on each element, for every element type, form and error of FR-COMP-031
level: functional
covers: [FR-COMP-031]
status: automated
automated_in:
  - tests/cases/lists/a_list_whose_name_ends_in_letters_is_read_at_an_index.ridgun
  - tests/cases/tensors/a_letter_of_the_places_of_a_read_that_the_result_lacks_is_said.ridgun
  - tests/cases/tensors/a_loop_joins_one_that_gives_several_tensors.ridgun
  - tests/cases/tensors/a_loop_that_stores_values_counts_each_at_every_way_of_storing.ridgun
  - tests/cases/tensors/a_map_joined_to_the_loop_it_reads_has_the_axes_of_that_loop.ridgun
  - tests/cases/tensors/a_row_past_a_word_stops_the_program.ridgun
  - tests/cases/tensors/a_table_added_up_keeps_its_axes_in_the_loop_after.ridgun
  - tests/cases/tensors/a_table_of_texts_with_its_axes_changed_at_its_last_use_gives_its_texts.ridgun
  - tests/cases/tensors/a_write_at_a_letter_that_goes_over_two_ranges_is_refused.ridgun
  - tests/cases/tensors/halves_from_bytes_of_a_wrong_length_exits.ridgun
  - tests/cases/tensors/part_of_a_tensor_of_a_rank_not_written_is_read_at_letters.ridgun
  - tests/cases/tensors/texts_side_by_side_have_a_holder_each.ridgun
  - tests/cases/tensors/the_axes_and_the_diagonal_of_a_tensor_of_values_are_read_and_written.ridgun
  - tests/cases/tensors/the_end_of_a_range_past_a_word_stops_the_program.ridgun
  - tests/cases/tensors/the_places_a_gather_reads_go_over_one_range_with_the_rest.ridgun
  - tests/cases/tensors/the_places_of_a_read_are_written_with_letters_as_any_read_of_its_statement.ridgun
  - tests/cases/tensors/the_second_letter_of_a_read_goes_over_one_range_too.ridgun
  - tests/cases/tensors/each_way_of_a_function_may_end_in_a_tensor_filled_with_a_value_it_owns.ridgun
  - tests/cases/tensors/words_read_with_no_step_and_a_count_past_any_memory_stop_the_run.ridgun
  - src/test/ridgun/test operator matrix.ridgun
  - tests/cases/perf/element_writes_in_place_cost_no_more_than_new_names.ridgun
  - tests/cases/tensors/a_total_is_a_number_after_its_loop.ridgun
  - tests/cases/tensors/bytes_as_words_and_tensors_side_by_side.ridgun
  - tests/cases/tensors/elementwise_index_of_reals_fails.ridgun
  - tests/cases/tensors/elementwise_index_out_of_range_exits.ridgun
  - tests/cases/tensors/elementwise_real_tensor_with_int_fails.ridgun
  - tests/cases/tensors/elementwise_selection_by_index.ridgun
  - tests/cases/tensors/elementwise_shapes_differ_exits.ridgun
  - tests/cases/tensors/elementwise_tensors_of_two_types_fails.ridgun
  - tests/cases/tensors/elementwise_width_conversion.ridgun
  - tests/cases/tensors/elementwise_write_by_index.ridgun
  - tests/cases/tensors/elementwise_write_by_index_out_of_range_exits.ridgun
  - tests/cases/tensors/fused_elementwise_expressions.ridgun
  - tests/cases/tensors/fused_loop_with_many_tensors_of_two_types.ridgun
  - tests/cases/tensors/fused_statements_share_one_loop.ridgun
  - tests/cases/tensors/fused_step_repeated_by_its_own_call.ridgun
  - tests/cases/tensors/fused_step_repeated_with_fixed_tensors_and_a_moving_number.ridgun
  - tests/cases/tensors/lent_destination_keeps_its_holders.ridgun
  - tests/cases/tensors/loop_reads_the_tensor_of_a_function_with_no_parameters.ridgun
  - tests/cases/tensors/mulhi_and_clmul_on_numbers_and_tensors.ridgun
  - tests/cases/tensors/one_loop_of_statements_on_one_tensor_under_two_names.ridgun
  - tests/cases/tensors/one_tensor_under_two_names_written_and_read_apart.ridgun
  - tests/cases/tensors/packed_u16_and_u32_tensors_wrap_at_their_width.ridgun
  - tests/cases/tensors/repeated_step_reads_a_tensor_after_a_moving_number.ridgun
  - tests/cases/tensors/tensor_bytes_of_a_word_tensor_fails.ridgun
  - tests/cases/tensors/tensor_name_with_a_subscript_bound_to_a_plain_value_fails.ridgun
  - tests/cases/tensors/tensor_name_with_a_subscript_bound_with_mut_fails.ridgun
  - tests/cases/tensors/tensor_sum_min_and_max_run_in_the_loop.ridgun
  - tests/cases/tensors/u32_element_out_of_range_exits.ridgun
  - tests/cases/tensors/words_from_bytes_of_a_wrong_length_exits.ridgun
  - tests/cases/tensors/words_in_bytes_at_any_place_and_byte_order.ridgun
  - tests/cases/tensors/words_of_the_wrong_width_fails.ridgun
  - tests/cases/tensors/words_out_of_the_bytes_exits.ridgun
  - tests/cases/tensors/write_and_read_apart_are_two_loops.ridgun
  - tests/cases/tensors/write_every_element_by_each_holder.ridgun
  - tests/cases/tensors/write_every_element_of_a_number_fails.ridgun
  - tests/cases/tensors/write_every_element_of_a_tensor_in_place.ridgun
  - tests/cases/tensors/write_every_element_of_another_element_type_fails.ridgun
  - tests/cases/tensors/write_every_element_of_another_shape_fails.ridgun
  - tests/cases/tensors/writes_in_place_repeated_by_a_counter.ridgun
  - tests/cases/perf/sixteen_writes_in_place_against_sixteen_new_names.ridgun
  - tests/cases/tensors/the_question_whether_written_tensors_are_apart_finds_a_shared_block_anywhere.ridgun
  - tests/runtime/run-blocks-apart.sh
  - tests/runtime/run-fuse-levels.sh
  - tests/cases/tensors/a_part_of_a_value_of_two_shapes_is_checked_where_a_shape_is_written.ridgun
  - tests/cases/tensors/a_field_of_two_shapes_is_checked_where_a_rank_is_written.ridgun
  - tests/cases/lists/the_block_of_a_map_is_its_list_and_goes_with_it.ridgun
  - tests/cases/tensors/a_sum_over_a_shared_letter_written_with_a_star_is_refused_and_named.ridgun
  - tests/cases/tensors/a_value_of_other_letters_than_the_place_it_is_written_at_is_made_whole.ridgun
  - tests/cases/tensors/a_width_of_a_whole_tensor_is_refused.ridgun
  - tests/cases/tensors/the_letters_of_an_expression_are_those_of_all_its_reads.ridgun
  - tests/cases/tensors/two_tensors_that_take_each_others_block_by_turns_hold_the_values_of_every_round.ridgun
---
# TS-COMP-031 — Element-wise expressions on tensors

## Preconditions / fixtures
- The compiler under test: `bin/ridgunc` (or `RIDGUNC=<path>`).
- Run the cases with `sh tests/run-groups.sh tensors`. Each case is built and run with the LLVM back end and with the pure x86-64 encoder.
- `FLAGS=--wasm sh tests/run-groups.sh tensors` runs the same cases on WebAssembly.
- With the LLVM back end the program runs the widest version of the loop the machine has (plain x86-64, AVX2 or AVX-512). `sh tests/runtime/run-fuse-levels.sh` runs eleven of the cases at each level (`RIDGUN_CPU=2`, `3`, `4`); that script carries the marker of this TS.
- The cases check results and errors. No case of this TS checks that the expression is one loop, or its speed.

## Steps / inputs
All paths are under `tests/cases/tensors/`.

### Expressions and element types
| Test file | What it checks |
|---|---|
| `fused_elementwise_expressions.ridgun` | An expression of any depth with numbers, on one dimension, along the first and along the last dimension, on `U8` and on `Real` tensors, with a number on the left. |
| `packed_u16_and_u32_tensors_wrap_at_their_width.ridgun` | `Tensor[U16]` and `Tensor[U32]`: `+ - * rotl rotr` wrap at the width, `/` and `%` by zero give 0, elements read and write as `Int`. |
| `u32_element_out_of_range_exits.ridgun` | Writing an `Int` outside `0..4294967295` into an element of a `Tensor[U32]` stops the program. |
| `elementwise_width_conversion.ridgun` | `e as U8`, `as U16`, `as U32`, `as U64` inside an expression with tensors of two element types, and on plain `Int`s. |
| `mulhi_and_clmul_on_numbers_and_tensors.ridgun` | `mulhi`, `clmul` and `clmulhi` on `Int`s and element-wise, at the width of the type. |
| `tensor_sum_min_and_max_run_in_the_loop.ridgun` | `tensor sum`, `tensor min` and `tensor max` of an expression or of a tensor: an `Int` for integer tensors (a sum of bytes is not cut), a `Real` for `Real` tensors, 0 for no elements. |

### Several statements, one loop
| Test file | What it checks |
|---|---|
| `fused_statements_share_one_loop.ridgun` | The eight statements of the quarter round of RFC 8439 2.1.1 give its result in every element. A tensor with another name is not written. A tensor read for the last time takes the result. |
| `fused_step_repeated_by_its_own_call.ridgun` | A function that does one step and calls itself with the results gives the result of the step done 0, 1, 2 and 20 times, on 300 elements. The operands keep their values. |
| `fused_step_repeated_with_fixed_tensors_and_a_moving_number.ridgun` | The same with tensors that do not change, a table read by index and a number that moves by a constant, for 0, 1, 2 and 9 times. |
| `fused_loop_with_many_tensors_of_two_types.ridgun` | Twelve statements that read two tables of two element types by index give the result of the statements done one by one. |

### Reading and writing by index
| Test file | What it checks |
|---|---|
| `elementwise_selection_by_index.ridgun` | `t_(index)` reads `t` at the index of each element: a table of bytes, an index of another element type, a permutation, an index that is an expression. |
| `elementwise_write_by_index.ridgun` | `t_(index) = value` writes each value at its index, in the order of the elements. The last one wins a place two of them name. |

### Bytes and words
| Test file | What it checks |
|---|---|
| `bytes_as_words_and_tensors_side_by_side.ridgun` | `tensor u32 from bytes`, `tensor u16 from bytes`, `tensor bytes` and `tensor interleave`. |
| `words_in_bytes_at_any_place_and_byte_order.ridgun` | `tensor get le32`, `be32`, `be16`, `le64`, `be64` at a place and with a step; `tensor put le32`, `be32`, `be64`, `le16`. |

### Errors at build time
| Test file | What it checks |
|---|---|
| `elementwise_real_tensor_with_int_fails.ridgun` | An operator between a `Real` tensor and an `Int` does not build. |
| `elementwise_tensors_of_two_types_fails.ridgun` | An operator between a `Tensor[U32]` and a `Tensor[U8]` does not build. |
| `elementwise_index_of_reals_fails.ridgun` | An index made of a `Real` tensor does not build. |
| `tensor_bytes_of_a_word_tensor_fails.ridgun` | `tensor bytes` of a `Tensor[U64]` does not build. |
| `words_of_the_wrong_width_fails.ridgun` | `tensor put le32` with a `Tensor[U16]` as its words does not build. |

### Errors at run time
| Test file | What it checks |
|---|---|
| `elementwise_shapes_differ_exits.ridgun` | Tensors of different numbers of elements stop the program. |
| `elementwise_index_out_of_range_exits.ridgun` | An index outside the tensor it reads stops the program. |
| `elementwise_write_by_index_out_of_range_exits.ridgun` | Writing by index outside the tensor stops the program. |
| `words_from_bytes_of_a_wrong_length_exits.ridgun` | `tensor u32 from bytes` of 5 bytes stops the program. |
| `words_out_of_the_bytes_exits.ridgun` | `tensor get le32` of a word that does not fit in the bytes stops the program. |

### Writing every element in place (`a_i = e`, point 16)
| Test file | What it checks |
|---|---|
| `write_every_element_of_a_tensor_in_place.ridgun` | `a_i = a_i + b_i` in a function that takes `a` and `b` (two `Tensor[U32 * 16]` of 1 and 2): the caller reads 3 in the first and the last element, a second name `kept = a` reads 3, `b` is 2, and the count of live blocks is the same before and after. Two writes on a tensor with one holder (`c_i = c_i * 3`, `c_i = c_i + 1`): 16, and no new block. The four writes of a quarter round give the same sum of first elements as the four new names, and no new block. `m_ij = m_ij * 2` on two dimensions. A tensor the expression does not read (`d_i = b_i`, `e_i = a_i + b_i`). `q_i = q_(p_i)` with `p = 1 2 3 3` on `1 2 3 4` leaves `2 3 4 4`. A `Real` tensor. `g_i = h_i as U32` from a `Tensor[U8]`. `z_ij = r1_ij xor r2_ij` with no `z` in scope makes a new name `z_ij` and leaves `r1`. |
| `write_every_element_of_another_shape_fails.ridgun` | `a_i = b_i + 1` with tensors of 3 and 4 elements stops the program: `runtime error: element-wise expression: the shapes differ`, exit status 1. |
| `write_every_element_of_another_element_type_fails.ridgun` | `a_i = r_i` with a `Tensor[U32]` and a `Tensor[Real]` does not build: `a write of the elements of a tensor of U32 takes an element-wise expression of that element type, got one of Real`. |
| `tensor_name_with_a_subscript_bound_to_a_plain_value_fails.ridgun` | `a_i = 5` with a tensor `a` in scope does not build: `'a_i = ...' writes the elements of the tensor 'a'`. |
| `tensor_name_with_a_subscript_bound_with_mut_fails.ridgun` | `mut a_i = 5` with a tensor `a` in scope does not build, with the same message. |
| `write_every_element_by_each_holder.ridgun` | `a_i = a_i + b_i` on tensors of four different elements, every element read: with one holder; with two holders (both names read `11 22 33 44`); through a parameter (the caller reads `21 42 63 84`, `b` keeps `10 20 30 40`). The eight writes of the quarter round of RFC 8439 2.1.1 on tensors of two elements give the values of the standard in both elements of `a`, `b`, `c`, `d`. Two writes in one block that each read their destination at other places (`x_i = x_(p_i)` twice, on two tensors). |
| `lent_destination_keeps_its_holders.ridgun` | After `a_i = a_i + b_i` and `c = a_i * 2` in one block: `a`, its second name `kept` and `c` read `3 3 6`. A function that makes two tensors, writes both and drops them, called 2 000 times: the live blocks do not change. A tensor written in the last statement that reads it, 2 000 times: the same. Two writes and no other result: `9 9`. |
| `writes_in_place_repeated_by_a_counter.ridgun` | `quarters a b c d k` (eight writes, then the call with `k - 1`): 1 time gives the values of RFC 8439 2.1.1; 2 times gives what 1 time and one more round give, in both elements of the four tensors; 0 times changes nothing. `climb` (a number that moves by 4): the values of 1 and of 3 times, read through a second name too. 50 times of both: no block reserved. `counted` (reads its counter) and `swapped` (gives its tensors in other places): the values of the functions as written. |
| `write_and_read_apart_are_two_loops.ridgun` | `a_i = b_(p_i)` then `b_i = b_i + 1`: `a` holds the old elements of `b` in the order of `p`. `b_i = b_i + 1` then `c_i = b_(p_i)`: the new ones. `d_i = d_i + 9` then `e_i = e_i + d_(0)`: 15. `g_i = g_i + f_(0)` then `f_i = f_i + 9`: 6. |
| `repeated_step_reads_a_tensor_after_a_moving_number.ridgun` | `step a b at k` with `a1 = a_i + at`, `b1 = b_i + a1_i`, `at + 4`, 3 times from zeros: `15 22`. |
| `perf/sixteen_writes_in_place_against_sixteen_new_names.ridgun` | The two `chacha rounds` of libs (commits `8b674b0`, `819dd23`), sixteen tensors of one element, ten double rounds, 20 000 times each: the same sum of words, and the time in place is no more than the time with new names plus a tenth. The two forms cost the same, so a bound with no margin fell on either side of the measure (1.1.4, x86-64: 207 ms against 207 ms failed); a tenth still refuses the 1.9 times of 1.0.86, which is what the case guards against. Each form runs five times, the two in turn, and the best time of each is compared: one run of each was decided by the load (1.1.65, x86_64-elf: 273 ms against 246 ms), and a busy machine makes a time longer, never shorter. The best of five showed a real difference on LLVM, 1.13 times, from the question whether the written tensors are apart (FINDINGS B32); 1.06 times from 1.1.65. |
| `tensors/the_question_whether_written_tensors_are_apart_finds_a_shared_block_anywhere.ridgun` | A loop of three statements that writes three tensors in place asks one question (builtin 167) and finds a shared block at any place of its list: the first tensor written given again as the table read by index, the last one given again as that table, two tables read that share a block (allowed), every tensor apart. Each line prints the values worked out by hand, statements one after the other, on LLVM and on the pure x86-64 encoder, whose runtimes each hold the question (FINDINGS B32). Aspects: result, targets, neighbours. |
| `write_every_element_of_a_number_fails.ridgun` | `n_i = b_i` with `n = 4` in scope does not build: `subscripts 'i' need a tensor, got Int`. |
| `tests/cases/perf/element_writes_in_place_cost_no_more_than_new_names.ridgun` | The quarter round as four writes in place, 200 000 times, takes no more than the same round with four new names plus 40 ms, gives the same words, and the program stays inside 40 MB. |

## Expected results (map to acceptance criteria)
- FR-COMP-031 AC-1 → `fused_elementwise_expressions.ridgun`.
- FR-COMP-031 AC-2 → `fused_elementwise_expressions.ridgun` (the line `one dimension`).
- FR-COMP-031 AC-3 → `fused_elementwise_expressions.ridgun` (the lines `first dimension` and `last dimension`).
- FR-COMP-031 AC-4 → `fused_elementwise_expressions.ridgun` (the lines `U8 wraps` and `Real`).
- FR-COMP-031 AC-5 → `packed_u16_and_u32_tensors_wrap_at_their_width.ridgun`.
- FR-COMP-031 AC-6 → `packed_u16_and_u32_tensors_wrap_at_their_width.ridgun` (read back), `u32_element_out_of_range_exits.ridgun` (the write that stops the program).
- FR-COMP-031 AC-7 → `fused_statements_share_one_loop.ridgun`.
- FR-COMP-031 AC-8 → `fused_statements_share_one_loop.ridgun`.
- FR-COMP-031 AC-9 → `elementwise_real_tensor_with_int_fails.ridgun`, `elementwise_tensors_of_two_types_fails.ridgun`.
- FR-COMP-031 AC-10 → `elementwise_shapes_differ_exits.ridgun`.
- FR-COMP-031 AC-11 → partly: the cases of this TS run with the LLVM back end at the widest level of the machine, with the pure x86-64 encoder, and with WebAssembly under `FLAGS=--wasm`. Levels 2, 3 and 4 are proven by `tests/runtime/run-fuse-levels.sh` for eleven of the cases of this TS; the other cases are not run at each level.
- FR-COMP-031 AC-12 → `elementwise_selection_by_index.ridgun`, `elementwise_index_out_of_range_exits.ridgun`, `elementwise_index_of_reals_fails.ridgun`.
- FR-COMP-031 AC-13 → `tensor_sum_min_and_max_run_in_the_loop.ridgun`.
- FR-COMP-031 AC-14 → `mulhi_and_clmul_on_numbers_and_tensors.ridgun`.
- FR-COMP-031 AC-15 → partly: `mulhi_and_clmul_on_numbers_and_tensors.ridgun` proves the values. "With and without the instruction of the processor" needs the run at level 2 of `tests/runtime/run-fuse-levels.sh` and the pure x86-64 encoder; Whether level 2 turns the instruction off was not checked for this document.
- FR-COMP-031 AC-16 → `src/test/ridgun/test operator matrix.ridgun` (rows `E`): each integer operator between two `U64`, `U8`, `U16` or `U32` tensors builds with the LLVM back end and with the pure x86-64 encoder and prints the two expected elements, or does not build where the row says `err`.
- FR-COMP-031 AC-17 → `fused_step_repeated_by_its_own_call.ridgun`.
- FR-COMP-031 AC-18 → `bytes_as_words_and_tensors_side_by_side.ridgun`, `words_from_bytes_of_a_wrong_length_exits.ridgun`, `tensor_bytes_of_a_word_tensor_fails.ridgun`.
- FR-COMP-031 AC-19 → not proven by an automated test of this TS. No test file in `tests/` or `src/test/` runs ChaCha20 on a page of 4096 bytes.
- FR-COMP-031 AC-20 → `fused_step_repeated_with_fixed_tensors_and_a_moving_number.ridgun`.
- FR-COMP-031 AC-21 → `words_in_bytes_at_any_place_and_byte_order.ridgun`, `words_out_of_the_bytes_exits.ridgun`, `words_of_the_wrong_width_fails.ridgun`.
- FR-COMP-031 AC-22 → `elementwise_width_conversion.ridgun`.
- FR-COMP-031 AC-23 → `elementwise_write_by_index.ridgun`, `elementwise_write_by_index_out_of_range_exits.ridgun`.
- FR-COMP-031 AC-24 → partly: `fused_loop_with_many_tensors_of_two_types.ridgun` proves the twelve statements. "One expression with more than 20 tensors of several types does not build" is not proven by an automated test of this TS.
- FR-COMP-031 AC-25 → `write_every_element_by_each_holder.ridgun` (every one of the four elements is read, for one holder, two holders and a parameter, each on its own line) and `write_every_element_of_a_tensor_in_place.ridgun` (first line, `3 3 3 2 0`, on 16 elements).
- FR-COMP-031 AC-26 → `write_every_element_of_a_tensor_in_place.ridgun`: the difference of live blocks is 0 for a parameter that also has a second holder, for a tensor with one holder (`c`) and for the four parameters of `quarter`. The three situations of holders are separate lines of `write_every_element_by_each_holder.ridgun` (values, not blocks). `element_writes_in_place_cost_no_more_than_new_names.ridgun` holds a bound of 40 MB over 200 000 rounds.
- FR-COMP-031 AC-27 → `write_every_element_by_each_holder.ridgun`: the eight writes of the quarter round give the values of RFC 8439 2.1.1 in every element (the same vector and the same expected numbers as the case of AC-7, `fused_statements_share_one_loop.ridgun`). `write_every_element_of_a_tensor_in_place.ridgun` and `element_writes_in_place_cost_no_more_than_new_names.ridgun` prove that the writes reserve no block.
- FR-COMP-031 AC-28 → `write_every_element_of_another_shape_fails.ridgun` (`a_i = b_i + 1` with 3 and 4 elements: `runtime error: element-wise expression: the shapes differ`, the message of point 15, and exit status 1; the message does not say the two shapes, and the criterion does not ask it), `write_every_element_of_another_element_type_fails.ridgun` (`Tensor[U32]` and `Tensor[Real]`: a build error), `write_every_element_of_a_number_fails.ridgun` (`n_i = b_i` with `n` an `Int`: `subscripts 'i' need a tensor, got Int`), `tensor_name_with_a_subscript_bound_to_a_plain_value_fails.ridgun` (`a_i = 5`: `'a_i = ...' writes the elements of the tensor 'a'`; the case checks this start of the message).
- FR-COMP-031 AC-29 → `write_every_element_of_a_tensor_in_place.ridgun` (the line `5 6`: `z_ij` is a new tensor and `r1` keeps 6; the line `2 3 4 4`). The names of the case are `z`, `r1`, `r2`, not `r`, `x`, `y`.
- FR-COMP-031 AC-30 → partly: the runner (`tests/run.ridgun`) builds each of the eight cases with the LLVM back end and with the pure x86-64 encoder, and with WebAssembly only when it is started with `--wasm` (`FLAGS=--wasm sh tests/run-groups.sh tensors perf`). With LLVM a case runs by itself at the widest level of the machine only. Levels 2, 3 and 4: `tests/runtime/run-fuse-levels.sh` takes `write_every_element_of_a_tensor_in_place.ridgun` (the case of AC-25, AC-26, AC-27 and AC-29) and `write_every_element_by_each_holder.ridgun` since 2026-11-25. The five cases of AC-28 and the `perf` case are not run at each level; the script takes only cases that promise an output and compares it without the exit status. The time bound of the `perf` case is checked on LLVM only.
- FR-COMP-031 AC-35 → `a_total_is_a_number_after_its_loop.ridgun`.
- FR-COMP-031 AC-36 → `loop_reads_the_tensor_of_a_function_with_no_parameters.ridgun` (LLVM and the pure x86-64 encoder; WebAssembly with `--wasm`).
- FR-COMP-031 AC-37 → `one_tensor_under_two_names_written_and_read_apart.ridgun`: five lines, each a value worked out by hand (one name twice; two tensors; a write then a read by index; a write then a read inside a number; all apart). Sizes of 4 elements only: a group of the LLVM back end is wider, the reading of the candidate ran sizes up to 1 000. `one_loop_of_statements_on_one_tensor_under_two_names.ridgun`: eight blocks of two statements, each printed beside its value by hand (the programs of the reading of the candidate).
- FR-COMP-031 AC-37, the question at every place of its list → `the_question_whether_written_tensors_are_apart_finds_a_shared_block_anywhere.ridgun`.
- FR-COMP-031 AC-31 → `lent_destination_keeps_its_holders.ridgun` (holders, blocks) and `perf/sixteen_writes_in_place_against_sixteen_new_names.ridgun` (time against new names; it also needs AC-32 to hold, since the form with new names repeats inside one loop).
- FR-COMP-031 AC-32 → `writes_in_place_repeated_by_a_counter.ridgun` (the values). That the step is taken: `tests/runtime/run-repeated-steps.sh` counts the blocks of a loop that runs several times in the IR the LLVM back end writes: as many for the step in place as for the step with new names, twice as many for both in one program, none for three steps that do not fit. It fails with 1.0.86 ("the step written in place has 0 blocks"). It is a step of `tests/gate.sh` and of the policy of the project. LLVM only: the rule is in the parser, before any back end.
- FR-COMP-031 AC-33 → `write_and_read_apart_are_two_loops.ridgun`, both orders, by index and inside a number.
- FR-COMP-031 AC-34 → `repeated_step_reads_a_tensor_after_a_moving_number.ridgun`.
- AC-31 to AC-34 at levels 2, 3 and 4: the four `tensors` cases are in `tests/runtime/run-fuse-levels.sh`; with the pure x86-64 encoder and WebAssembly through the runner.
- beyond the criteria → `write_every_element_of_a_tensor_in_place.ridgun` also proves point 16 for a write on two dimensions (`m_ij = m_ij * 2`), on a `Real` tensor, with `as U32` from a `Tensor[U8]`, and into a tensor the expression does not read. `element_writes_in_place_cost_no_more_than_new_names.ridgun` proves that the writes in place cost no more time than new names (ADR-0020); no criterion states a time.

Not proven by an automated test of this TS (points of the Statement that no criterion and no case checks):
- Point 5 (one pass, no call and no allocation per operator) and point 8 (three versions of the loop in the program): the cases compare results only.

- FR-COMP-031 point 15 → a part of a value comes down with its type (FINDINGS E711): `a_part_of_a_value_of_two_shapes_is_checked_where_a_shape_is_written.ridgun` (a field, an element of a list, what a function gives), `a_field_of_two_shapes_is_checked_where_a_rank_is_written.ridgun` (the run stops where the rank is written) and `functions_of_a_choice_that_give_tensors_of_two_shapes_are_checked_where_a_rank_is_written.ridgun`.

- FR-COMP-031 point 16 → `tests/runtime/run-blocks-apart.sh`: a loop over tensors the build knows to be two blocks is written for several lanes with no test of it, and one over two it does not know keeps the test; `two_tensors_that_take_each_others_block_by_turns_hold_the_values_of_every_round.ridgun`: what is known holds for one run of the loop.

## Not covered here (to avoid duplication)
- see TS-COMP-030 for the value of each element-wise operator on `U64` and `Real` tensors against the scalar operator, and for `Real` special values.
- see TS-COMP-034 for processor operations (`arch ::`), groups, and loops over the rows of a table.
- see TS-COMP-020 for tensors of any element type and TS-COMP-022 for `Tensor[U8]` as bytes (strings, files, system calls).
- see TS-COMP-011 for bounds of time and memory of tensor code.
- Signed packed types, comparisons inside an expression and ARM64 are out of the scope of FR-COMP-031.

## Tests that got the marker on 2026-11-25
These files proved a criterion of this TS, or a point of its requirement, and carried no marker. They carry `@tests TS-COMP-031` now and are in `automated_in`. What each one proves, as it was written when the list was made:

- `tests/runtime/run-fuse-levels.sh` → FR-COMP-031 AC-11 (the same output at levels 2, 3 and 4 of the LLVM back end).
- `src/test/ridgun/test operator matrix.ridgun` → FR-COMP-031 AC-16 (rows `E`). The same file proves FR-COMP-030 AC-6 and is also named in TS-COMP-030; it can carry both markers.

## The module `fuse` (1.1.18, ADR-0026 step 3)
`tests/runtime/run-fuse-module.sh` was deleted on os2/warp (step 5 of 08) with `lib/fuse/`; the loops on tensors are written by stage 7 and 8 of the new line.
