---
id: TS-COMP-020
title: A `Tensor` holds elements of any type, with typed elements, initial values, bounds errors, list conversion and copies on send
level: functional
covers: [FR-COMP-020]
status: automated
automated_in:
  - tests/cases/adts/a_value_that_may_be_absent_changed_in_a_round_and_in_lines_is_read_only_where_it_is_there.ridgun
  - tests/cases/parallel/a_line_that_reads_the_tensor_of_values_another_line_writes_does_not_build.ridgun
  - tests/cases/parallel/eight_lines_that_share_one_list_write_a_tensor_of_it.ridgun
  - tests/cases/parallel/lines_beside_others_write_a_tensor_of_values.ridgun
  - tests/cases/parallel/the_code_after_the_lines_writes_the_element_a_line_gave_last.ridgun
  - tests/cases/tensors/a_tensor_literal_holds_values_of_any_type.ridgun
  - tests/cases/tensors/the_axes_and_the_diagonal_of_a_tensor_of_values_are_read_and_written.ridgun
  - tests/cases/tensors/a_tensor_of_reals_shows_its_values_at_any_depth.ridgun
  - tests/cases/tensors/a_tensor_of_ints_shows_ints_at_any_depth.ridgun
  - tests/cases/tensors/showing_tensors_in_a_list_many_times_keeps_memory_flat.ridgun
  - tests/cases/tensors/a_row_and_a_column_of_a_table_of_reals_are_read_and_written.ridgun
  - tests/cases/tensors/a_row_written_into_a_value_that_is_no_tensor_does_not_build.ridgun
  - tests/cases/tensors/a_column_read_with_an_index_that_is_no_integer_does_not_build.ridgun
  - tests/cases/tensors/a_row_written_with_a_value_that_is_no_tensor_does_not_build.ridgun
  - tests/cases/tensors/an_element_written_with_a_value_of_another_type_is_said_at_the_value.ridgun
  - tests/cases/tensors/rows_and_columns_of_a_table_moved_a_million_times_keep_memory_and_time.ridgun
  - tests/cases/tensors/a_tensor_pattern_takes_a_tensor_of_any_kind.ridgun
  - tests/cases/tensors/a_tensor_keeps_every_dimension_whatever_its_rank.ridgun
  - tests/cases/perf/tensor_creation_of_any_element_type.ridgun
  - tests/cases/tensors/gen_tensor_2d_read_out_of_range_exits.ridgun
  - tests/cases/tensors/gen_tensor_arithmetic_fails.ridgun
  - tests/cases/tensors/gen_tensor_defaults_and_with.ridgun
  - tests/cases/tensors/gen_tensor_einsum_fails.ridgun
  - tests/cases/tensors/gen_tensor_elementwise_fails.ridgun
  - tests/cases/tensors/gen_tensor_list_conversion.ridgun
  - tests/cases/tensors/gen_tensor_memory_is_freed.ridgun
  - tests/cases/tensors/gen_tensor_of_strings_reads_and_writes.ridgun
  - tests/cases/tensors/gen_tensor_read_out_of_range_exits.ridgun
  - tests/cases/tensors/gen_tensor_shape_patterns.ridgun
  - tests/cases/tensors/a_tensor_of_values_of_three_dimensions_is_shown_compared_listed_and_sent.ridgun
  - tests/cases/tensors/an_index_past_any_of_four_dimensions_stops_the_program.ridgun
  - tests/cases/tensors/every_operation_on_elements_goes_over_three_to_five_dimensions.ridgun
  - tests/cases/tensors/rows_of_three_and_four_dimensions_are_gone_over_by_map_and_by_blocks.ridgun
  - tests/cases/tensors/tensors_of_three_to_five_dimensions_hold_and_give_their_elements_and_rows.ridgun
  - tests/cases/tensors/gen_tensor_without_default_fails.ridgun
  - tests/cases/tensors/gen_tensor_write_out_of_range_exits.ridgun
  - tests/cases/tensors/generic_tensor_written_through_numeric_parameter.ridgun
  - tests/cases/tensors/int_into_real_tensor_fails.ridgun
  - tests/cases/tensors/numeric_tensor_of_any_rank_with_value.ridgun
  - tests/cases/tensors/numeric_tensor_read_out_of_range_exits.ridgun
  - tests/cases/tensors/numeric_tensor_write_out_of_range_exits.ridgun
  - tests/cases/tensors/real_tensor_contraction.ridgun
  - tests/cases/tensors/a_product_without_indices_is_the_matrix_product.ridgun
  - tests/cases/tensors/a_product_without_indices_of_rank_three_fails.ridgun
  - tests/cases/tensors/a_product_without_indices_inside_alternatives_and_lambdas.ridgun
  - tests/cases/tensors/a_product_without_indices_on_every_back_end.ridgun
  - tests/cases/tensors/a_product_without_indices_leaks_no_blocks.ridgun
  - tests/cases/tensors/the_forms_with_indices_next_to_a_product_without_them.ridgun
  - tests/cases/tensors/real_tensor_elements_are_reals.ridgun
  - tests/cases/tensors/real_tensor_literal_and_typed_echo.ridgun
  - tests/cases/tensors/real_tensor_writes_keep_their_bits.ridgun
  - tests/cases/tensors/tensor_column_out_of_range_exits.ridgun
  - tests/cases/tensors/tensor_from_list_built_at_run_time.ridgun
  - tests/cases/tensors/tensor_literal_mixing_int_and_real_fails.ridgun
  - tests/cases/tensors/tensor_sent_to_agent_is_copied.ridgun
  - tests/cases/tensors/tensor_with_wrong_value_type_fails.ridgun
  - tests/cases/tensors/a_function_that_keeps_its_answers_tells_tensors_apart.ridgun
  - tests/cases/tensors/a_map_over_a_tensor_of_lists_goes_over_its_elements_and_not_into_them.ridgun
  - tests/cases/tensors/a_tensor_of_values_sent_to_an_agent_is_a_copy_and_a_list_beside_it_is_not_changed.ridgun
  - tests/cases/tensors/a_tensor_of_values_shares_none_of_its_places_with_a_list_or_a_row_of_it.ridgun
  - tests/cases/tensors/an_element_of_a_tensor_of_values_written_many_times_keeps_the_last.ridgun
  - tests/cases/tensors/the_axes_of_a_tensor_of_values_are_kept_when_one_of_them_is_empty.ridgun
  - tests/cases/agents/a_tensor_at_any_depth_of_a_message_is_copied_for_the_agent.ridgun
  - tests/cases/agents/a_message_of_a_type_that_can_hold_a_tensor_is_sent_when_it_holds_none.ridgun
  - tests/cases/agents/the_reply_of_an_agent_is_a_copy_of_its_mutable_parts.ridgun
  - tests/cases/agents/the_first_state_and_the_captures_of_a_step_go_to_the_agent_as_copies.ridgun
  - tests/cases/agents/tensors_copied_for_agents_and_their_replies_are_freed.ridgun
  - tests/cases/agents/a_message_without_mutable_data_is_given_as_it_is.ridgun
  - tests/cases/tensors/a_tensor_against_a_number_is_refused_with_what_there_is.ridgun
  - tests/cases/tensors/an_order_between_tensors_is_refused_with_what_there_is.ridgun
  - tests/cases/tensors/tensors_of_two_sizes_are_not_equal_however_they_are_read.ridgun
---
# TS-COMP-020 — Tensors of any element type

FR-COMP-020 has no section "Acceptance Criteria". This TS maps the tests to the numbered items of its section "Requirements" (§1 to §13).

Thirty tests are functional. `tensor_creation_of_any_element_type.ridgun` is a performance test: it has a time limit (`max-ms: 1000`).

## Preconditions / fixtures
- The compiler `bin/ridgunc` (or the one named by `RIDGUNC`).
- The LLVM tools for the LLVM path. The runner builds each case two times: for LLVM and for the pure x86-64 encoder (`--target x86_64-elf`). Both builds must give the same output and exit status.
- A machine that is not loaded, for the time limit of the performance case. Do not run the group under `nice`.
- Run: `sh tests/run-groups.sh tensors perf`. For WebAssembly: `FLAGS=--wasm sh tests/run-groups.sh tensors perf`.

## Steps / inputs
### Element types, reads and writes
- `tests/cases/tensors/gen_tensor_of_strings_reads_and_writes.ridgun`: a tensor of `String` is written and read in place in one and two dimensions, is passed by reference to functions, shows its elements with `echo` and compares with `==`.
- `tests/cases/tensors/gen_tensor_shape_patterns.ridgun`: shape patterns match tensors of non-numeric elements by rank and bind their dimensions, also for list elements, generic element types and numeric tensors.
- `tests/cases/tensors/generic_tensor_written_through_numeric_parameter.ridgun`: a tensor made by a generic function keeps the writes made through an `Int` or `Real` tensor parameter and through a generic parameter. A numeric tensor keeps the writes made through a generic parameter.
- `tests/cases/tensors/a_tensor_of_values_of_three_dimensions_is_shown_compared_listed_and_sent.ridgun` (1.1.68.179): tensors of three and four dimensions of texts, truths and pairs are shown, compared, copied, taken as lists and sent to an agent.
- `tests/cases/tensors/an_index_past_any_of_four_dimensions_stops_the_program.ridgun` (1.1.68.179): an index past any of four dimensions, on a read or a write, stops the program.
- `tests/cases/tensors/every_operation_on_elements_goes_over_three_to_five_dimensions.ridgun` (1.1.68.179): operations on elements over three to five dimensions.
- `tests/cases/tensors/rows_of_three_and_four_dimensions_are_gone_over_by_map_and_by_blocks.ridgun` (1.1.68.179): the rows of three and four dimensions are gone over by `map` and by blocks.
- `tests/cases/tensors/tensors_of_three_to_five_dimensions_hold_and_give_their_elements_and_rows.ridgun` (1.1.68.179): tensors of three to five dimensions of numbers and of texts: elements read and written, rows taken and written, sizes bound by a pattern.

### Element typing of numeric tensors
- `tests/cases/tensors/real_tensor_elements_are_reals.ridgun`: an element of a `Real` tensor is a `Real` through a parameter, a return value and two indices. `Int` tensors keep `Int` elements.
- `tests/cases/tensors/real_tensor_writes_keep_their_bits.ridgun`: a `Real` written into a `Real` tensor of one, two or three dimensions reads back as the same `Real`. The writes free every replaced value.
- `tests/cases/tensors/int_into_real_tensor_fails.ridgun`: storing an `Int` in an element of a `Real` tensor is a compile error.
- `tests/cases/tensors/real_tensor_literal_and_typed_echo.ridgun`: a tensor literal of `Real`s keeps its values. `echo` and string interpolation show every numeric tensor (variable, function result, slice) with its element type.
- `tests/cases/tensors/tensor_literal_mixing_int_and_real_fails.ridgun`: a tensor literal that mixes `Int` and `Real` is a compile error.
- `tests/cases/tensors/a_tensor_literal_holds_values_of_any_type.ridgun`: a tensor is written with texts, lists and values of a type, and lets them go at its end.

### Initial values
- `tests/cases/tensors/gen_tensor_defaults_and_with.ridgun`: an allocation without an initial value uses the default of the element type (`False`, `[]`, `""`, the `Char` of code 0). `with v` gives any initial value: `String`, ADT, tuple, `Char`, `Real` and `Int`.
- `tests/cases/tensors/gen_tensor_without_default_fails.ridgun`: an allocation of a tensor of tuples without an initial value is a compile error.
- `tests/cases/tensors/tensor_with_wrong_value_type_fails.ridgun`: the value after `with` must have the element type (`Int` into a `Real` tensor is a compile error).
- `tests/cases/tensors/numeric_tensor_of_any_rank_with_value.ridgun`: a numeric tensor of three or four dimensions keeps its whole shape, starts at zero or at the value given with `with`, and keeps a write to its last element.

### Memory
- `tests/cases/tensors/gen_tensor_memory_is_freed.ridgun`: a loop that creates, writes, converts and drops tensors of non-numeric elements leaves no live heap block.

### Numeric-only operations
- `tests/cases/tensors/gen_tensor_arithmetic_fails.ridgun`: `+` between two tensors of `String` is a compile error.
- `tests/cases/tensors/gen_tensor_elementwise_fails.ridgun`: an element-wise operator on tensors of `Bool` is a compile error.
- `tests/cases/tensors/gen_tensor_einsum_fails.ridgun`: `@` on tensors of `String` is a compile error.
- `tests/cases/parallel/lines_beside_others_write_a_tensor_of_values.ridgun`: lines of `||` write the elements of a tensor of texts and of lists. `tests/cases/parallel/eight_lines_that_share_one_list_write_a_tensor_of_it.ridgun`: eight of them share one list, at two sizes; as many blocks are freed as made.
- `tests/cases/tensors/real_tensor_contraction.ridgun`: `@` on `Real` tensors computes with `Real`s: a matrix product, the order of the result indices, a full contraction, three operands, an operand of rank 3, and no leaked blocks.
- `tests/cases/tensors/a_product_without_indices_is_the_matrix_product.ridgun` (1.1.12): `a @ b` without indices is the matrix product `a_ik @ b_kj`, on Reals and Ints, in a function, in a chain and next to the indexed form. `a_product_without_indices_of_rank_three_fails.ridgun`: a known rank other than 2 stops the build. `a_product_without_indices_inside_alternatives_and_lambdas.ridgun` (context: a guard with a recursive call as operand, a lambda, alternatives on a Bool), `a_product_without_indices_on_every_back_end.ridgun` (targets: matrices that are not square, Reals and Ints), `a_product_without_indices_leaks_no_blocks.ridgun` (memory) and `the_forms_with_indices_next_to_a_product_without_them.ridgun` (neighbours: the indexed and element-wise forms keep their meaning). Not covered: locals made with `with` have no dimensions for the type checker, so a wrong rank on them builds (FINDINGS A51).

### Index out of range
Each case expects `runtime error: tensor index out of range` and exit status 1.
- `tests/cases/tensors/gen_tensor_read_out_of_range_exits.ridgun`: a read of a tensor of `String` outside its shape.
- `tests/cases/tensors/gen_tensor_2d_read_out_of_range_exits.ridgun`: a read of a two-dimensional tensor of `String` with a column outside its shape, after valid reads of the first and last element.
- `tests/cases/tensors/gen_tensor_write_out_of_range_exits.ridgun`: a write to a two-dimensional tensor of `String` outside its shape.
- `tests/cases/tensors/numeric_tensor_read_out_of_range_exits.ridgun`: a read of a numeric tensor of three dimensions outside its shape.
- `tests/cases/tensors/numeric_tensor_write_out_of_range_exits.ridgun`: a write to a `Real` tensor at a negative index. A negative index does not count from the end.
- `tests/cases/tensors/tensor_column_out_of_range_exits.ridgun`: a column slice and a column write outside a numeric matrix.

### Lists
- `tests/cases/tensors/gen_tensor_list_conversion.ridgun`: `tensor from list` copies a list of any element type into a tensor. `tensor to list` copies a tensor back. A write to the tensor leaves the source list unchanged.
- `tests/cases/tensors/tensor_from_list_built_at_run_time.ridgun`: `tensor from list` gives the elements of the list in order, also for a list built at run time by prepending and for the tail of a list, with `Int`, `String` and record elements.

### Sending tensors
- `tests/cases/tensors/tensor_sent_to_agent_is_copied.ridgun`: a tensor given to an agent with `ask` (alone, in a tuple, as a function result), or given as the initial state is a copy. A write on the receiving side never reaches the tensor of the sender.
- `tests/cases/tensors/a_function_that_keeps_its_answers_tells_tensors_apart.ridgun` (1.1.68.179): an `idem` function tells tensors apart by their elements and their axes.
- `tests/cases/tensors/a_map_over_a_tensor_of_lists_goes_over_its_elements_and_not_into_them.ridgun` (1.1.68.179): a map over a tensor of lists, of pairs or of tensors takes each element whole.
- `tests/cases/tensors/a_tensor_of_values_sent_to_an_agent_is_a_copy_and_a_list_beside_it_is_not_changed.ridgun` (1.1.68.179): a tensor of texts sent to an agent is a copy.
- `tests/cases/tensors/a_tensor_of_values_shares_none_of_its_places_with_a_list_or_a_row_of_it.ridgun` (1.1.68.179): a list, a row, a part and a tensor made of a list each have their own places.
- `tests/cases/tensors/an_element_of_a_tensor_of_values_written_many_times_keeps_the_last.ridgun` (1.1.68.179): a million writes and reads of a text in a tensor leave no block behind.
- `tests/cases/tensors/the_axes_of_a_tensor_of_values_are_kept_when_one_of_them_is_empty.ridgun` (1.1.68.179): the axes of a tensor of texts are kept when one is empty.
- `tests/cases/agents/a_tensor_at_any_depth_of_a_message_is_copied_for_the_agent.ridgun` (result, context): a tensor in a field of a declared type (made in place or by another function), in a type that holds it through another, in a list, in constructors inside a list, in a record, and a tensor of texts in a field, go to the agent as copies; the agent writes them and the sender's tensors keep their values (ADR-0041).
- `tests/cases/agents/a_message_of_a_type_that_can_hold_a_tensor_is_sent_when_it_holds_none.ridgun` (errors, neighbours): `Close` of a type that can hold a tensor is sent in place, from a function and from a name, and `Put (Bytes b)` copies its tensor of bytes; up to 1.1.52 the first three were a compile error (FINDINGS A155, the report of the libs team).
- `tests/cases/agents/the_reply_of_an_agent_is_a_copy_of_its_mutable_parts.ridgun` (result, context): the reply is copied for every form of agent: a step that gives its state, a pair that shares a tensor with the state, a reply in a constructor, `try receive from`, `agent state` of a sink, and a step without state that gives a tensor it captured; and the reply taken again from its place is as it came.
- `tests/cases/agents/the_first_state_and_the_captures_of_a_step_go_to_the_agent_as_copies.ridgun` (result, neighbours): the first state of an agent and of a sink, and the tensor captured by a partial call or a lambda, go as copies; messages of numbers, texts and lists of numbers are answered as before.
- `tests/cases/agents/tensors_copied_for_agents_and_their_replies_are_freed.ridgun` (memory, targets): 50000 asks of a list of two constructors with a tensor each, and 50000 replies of a state with a tensor, stay inside 20 MB on both back ends.
- `tests/cases/agents/a_message_without_mutable_data_is_given_as_it_is.ridgun` (speed, neighbours): a list of 200000 numbers asked 2000 times takes no copy (400 ms limit; a copy of it takes 820 ms).

### Speed
- `tests/cases/perf/tensor_creation_of_any_element_type.ridgun`: the creation of a tensor of `String` and of a tensor of a generic element type, 1 000 000 elements each, and a 120 x 120 `Real` matrix product, all end in under 1 000 ms.

## Expected results (map to acceptance criteria)
- FR-COMP-020 §1 (element types) → partly: `gen_tensor_defaults_and_with.ridgun`, `gen_tensor_of_strings_reads_and_writes.ridgun`, `gen_tensor_shape_patterns.ridgun`. They use the bracket forms with `String`, `Bool`, `Char`, lists, a tuple, an ADT and a generic type. No test uses the form with parentheses (`Tensor(T, n ...)`) with a non-numeric type.
- FR-COMP-020 §2 (element typing) → `real_tensor_elements_are_reals.ridgun`, `real_tensor_writes_keep_their_bits.ridgun`, `int_into_real_tensor_fails.ridgun`, `gen_tensor_of_strings_reads_and_writes.ridgun`
- FR-COMP-020 §3 (reads and writes) → partly: `gen_tensor_of_strings_reads_and_writes.ridgun`, `real_tensor_writes_keep_their_bits.ridgun`. They prove reads and writes in place. No test measures that an access takes constant time.
- FR-COMP-020 §4 (passing by reference) → partly: `gen_tensor_of_strings_reads_and_writes.ridgun`, `generic_tensor_written_through_numeric_parameter.ridgun`. A write through a parameter reaches the tensor of the caller. No test proves that a returned tensor is not a copy.
- FR-COMP-020 §5 (memory) → `gen_tensor_memory_is_freed.ridgun`, `real_tensor_writes_keep_their_bits.ridgun`, `real_tensor_contraction.ridgun` (no leaked blocks). The tests count live blocks at the end; they do not count references one by one.
- FR-COMP-020 §6 (initial values) → partly: `gen_tensor_defaults_and_with.ridgun`, `gen_tensor_without_default_fails.ridgun`, `tensor_with_wrong_value_type_fails.ridgun`, `numeric_tensor_of_any_rank_with_value.ridgun`. The compile error for a missing default is tested for a tuple only, not for a record or an ADT.
- FR-COMP-020 §7 (numeric-only operations) → partly: `gen_tensor_einsum_fails.ridgun`, `gen_tensor_arithmetic_fails.ridgun`, `gen_tensor_elementwise_fails.ridgun`. No test of this TS names a matrix product of tensors of non-numeric elements. The `Tensor_GPU` sentence is proven by `tensor_gpu_of_string_fails.ridgun` and `tensor_gpu_of_bool_in_signature_fails.ridgun` of TS-COMP-018.
- FR-COMP-020 §8 (index out of range) → partly: `gen_tensor_read_out_of_range_exits.ridgun`, `gen_tensor_2d_read_out_of_range_exits.ridgun`, `gen_tensor_write_out_of_range_exits.ridgun`, `numeric_tensor_read_out_of_range_exits.ridgun`, `numeric_tensor_write_out_of_range_exits.ridgun`, `tensor_column_out_of_range_exits.ridgun`. No test of this TS takes a row slice (`m_(r,)`) out of range. An access with fewer indices than the rank was not seen in a case line.
- FR-COMP-020 §9 (lists) → partly: `gen_tensor_list_conversion.ridgun`, `tensor_from_list_built_at_run_time.ridgun`. They prove the results. No test measures that the conversion has no per-element cost in Ridgun code.
- FR-COMP-020 §10, the same text at any depth (1.1.56, FINDINGS A52) → `a_tensor_of_reals_shows_its_values_at_any_depth` (result, context: a List, a tuple, a constructor, a text, an element-wise result, a call in a List, a row, a column, a filled and a zero tensor), `a_tensor_of_ints_shows_ints_at_any_depth` (result, neighbours: the same for Ints, and `==` still ignores how a tensor was made), `showing_tensors_in_a_list_many_times_keeps_memory_flat` (memory, speed). WebAssembly and the images with the old runtime are not run here; the old runtime keeps its own text of a tensor (TASK-0096).
- FR-COMP-020 §10 on every target (1.1.56, FINDINGS A160) → `a_row_and_a_column_of_a_table_of_reals_are_read_and_written` (targets, result, errors: a row bound to a name and passed to a function, a column read, a row and a column written, a column written out of range). Not covered: the images that keep the blob (Windows, macOS), which have no kind.
- FR-COMP-020 §3 and §10, the type of a tensor whatever its kind (1.1.56) → `a_tensor_pattern_takes_a_tensor_of_any_kind` (neighbours, result: a pattern of a tensor on a literal of Reals and of Ints, a fill, a row, an element-wise result).
- FR-COMP-020 §3 and §9, every rank (1.1.56, FINDINGS A161) → `a_tensor_keeps_every_dimension_whatever_its_rank` (result, targets, neighbours: a fill of Reals of rank 17, of Ints of rank 18, a literal of rank 17, bytes of rank 17, a fused sum of 1 100 terms). Not covered: a product of 17 operands or more (`__rg_rt_einsum`), packed tensors of rank 17 or more.
- FR-COMP-020 §10 (showing and comparing) → `gen_tensor_of_strings_reads_and_writes.ridgun`, `real_tensor_literal_and_typed_echo.ridgun`, `tensor_literal_mixing_int_and_real_fails.ridgun`
- FR-COMP-020 §11 (parallel writes) → `lines_beside_others_write_a_tensor_of_values.ridgun`, `eight_lines_that_share_one_list_write_a_tensor_of_it.ridgun`
- FR-COMP-020 §12 (backends) → partly: the runner builds every case of this TS for LLVM and for the pure x86-64 encoder. No test runs on the ARM64 encoder, Mach-O 64 or PE32+. The requirement says that ARM64 emits placeholders.
- FR-COMP-020 §13 (sending tensors, ADR-0041) → `tensor_sent_to_agent_is_copied.ridgun` and the six cases of `tests/cases/agents/` named above: tensors at any depth of a message, a first state, a captured operand and a reply are copied; values of types without mutable data are not. Not covered: the ARM64 back end (its runtime is stubs, TASK-0096).
- beyond the criteria → `gen_tensor_shape_patterns.ridgun` proves the shape patterns that the Statement names. `a_tensor_literal_holds_values_of_any_type.ridgun`, `generic_tensor_written_through_numeric_parameter.ridgun`, `real_tensor_contraction.ridgun` and `tensor_creation_of_any_element_type.ridgun` prove points of the section "Implementation status (0.9.45)" that no numbered requirement states: the message for a literal of non-numeric elements, writes to a generic tensor through a numeric parameter, `@` on `Real` tensors, and the speed of creation.

- FR-COMP-020 §10, the parts of a form over tensors (1.1.62, FINDINGS A171, ADR-0043) → `a_row_written_into_a_value_that_is_no_tensor_does_not_build` (errors: a row write into a list says it needs a tensor and the type it got, at the line of the write since 1.1.63, FINDINGS A172), `a_column_read_with_an_index_that_is_no_integer_does_not_build` (errors, context: a column read with a text as its index inside the operand of a call is said at its place; the column read with an integer beside it builds), `rows_and_columns_of_a_table_moved_a_million_times_keep_memory_and_time` (memory, speed, result: a million row reads, row writes and column writes, and half a million tensors made with a value, under 20 MB and 4 s). `a_row_written_with_a_value_that_is_no_tensor_does_not_build` (errors, 1.1.63: the value of a row write that is no tensor, "a row write takes a tensor as its value, got Int", at the line of the write), `an_element_written_with_a_value_of_another_type_is_said_at_the_value` (errors, context, 1.1.63: `t_(i) = v` with a text into a tensor of Reals is said at the place of the value, FINDINGS A172). Not covered: the maps over rows, columns and elements given a value that is no tensor (the same check, `form tensor part`); a write whose value is a literal or a name in lower case, still said at the declaration (FINDINGS A172, open).

- FR-COMP-020 point 10 → `tensors_of_two_sizes_are_not_equal_however_they_are_read.ridgun`; an order between tensors and a tensor against a number: the two cases that end in `is_refused_with_what_there_is`.

## Not covered here (to avoid duplication)
- `Tensor_GPU` element types and the numeric element types of `Tensor`: see TS-COMP-018.
- `Tensor[U8]` and `Tensor[Byte]` as packed bytes, with their own runtime errors: see TS-COMP-022.
- Element-wise operators on numeric tensors, fused loops, packed `U16` and `U32` tensors and words in bytes (the `elementwise_*`, `fused_*`, `packed_*` and `words_*` cases of `tests/cases/tensors/`): see TS-COMP-030 and TS-COMP-031.
- Processor operations on tensors (the `arch_*` and `group_*` cases of `tests/cases/tensors/`): see TS-COMP-034.
- The runtime error when no clause matches, which §8 takes as its model: see TS-COMP-017.
- Sparse tensors (FR-COMP-019): no TS exists for them.

## Tests without a marker that belong here
none

## What a type holds is read from its declaration (1.1.50, FINDINGS A149)
| Test | What it checks |
|---|---|
| `agents/a_tensor_at_any_depth_of_a_message_is_copied_for_the_agent` | From 1.1.53 (ADR-0041) the `Board` made by another function and the `Wrap` of a `Board` are sent, as copies; the case of 1.1.50 that refused them is removed with the error. |
| `agents/a_message_of_a_declared_type_made_elsewhere_reaches_the_agent` (TS-COMP-009) | A message of a type without a tensor made elsewhere is sent and answered on both back ends (result, neighbours, targets). |
