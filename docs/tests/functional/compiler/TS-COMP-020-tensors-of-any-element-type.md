---
id: TS-COMP-020
title: A `Tensor` holds elements of any type, with typed elements, initial values, bounds errors, list conversion and copies on send
level: functional
covers: [FR-COMP-020]
status: automated
automated_in:
  - tests/cases/perf/tensor_creation_of_any_element_type.ridgun
  - tests/cases/tensors/gen_tensor_2d_read_out_of_range_exits.ridgun
  - tests/cases/tensors/gen_tensor_arithmetic_fails.ridgun
  - tests/cases/tensors/gen_tensor_defaults_and_with.ridgun
  - tests/cases/tensors/gen_tensor_einsum_fails.ridgun
  - tests/cases/tensors/gen_tensor_elementwise_fails.ridgun
  - tests/cases/tensors/gen_tensor_list_conversion.ridgun
  - tests/cases/tensors/gen_tensor_memory_is_freed.ridgun
  - tests/cases/tensors/gen_tensor_of_strings_reads_and_writes.ridgun
  - tests/cases/tensors/gen_tensor_parallel_write_fails.ridgun
  - tests/cases/tensors/gen_tensor_read_out_of_range_exits.ridgun
  - tests/cases/tensors/gen_tensor_shape_patterns.ridgun
  - tests/cases/tensors/gen_tensor_three_dims_fails.ridgun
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
  - tests/cases/tensors/tensor_in_record_message_fails.ridgun
  - tests/cases/tensors/tensor_literal_mixing_int_and_real_fails.ridgun
  - tests/cases/tensors/tensor_literal_of_strings_fails.ridgun
  - tests/cases/tensors/tensor_sent_to_agent_is_copied.ridgun
  - tests/cases/tensors/tensor_with_wrong_value_type_fails.ridgun
  - tests/cases/tensors/a_message_whose_type_holds_a_tensor_is_refused_when_the_sender_does_not_name_its_constructor.ridgun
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
- `tests/cases/tensors/gen_tensor_three_dims_fails.ridgun`: a tensor of non-numeric elements with three dimensions is a compile error.

### Element typing of numeric tensors
- `tests/cases/tensors/real_tensor_elements_are_reals.ridgun`: an element of a `Real` tensor is a `Real` through a parameter, a return value and two indices. `Int` tensors keep `Int` elements.
- `tests/cases/tensors/real_tensor_writes_keep_their_bits.ridgun`: a `Real` written into a `Real` tensor of one, two or three dimensions reads back as the same `Real`. The writes free every replaced value.
- `tests/cases/tensors/int_into_real_tensor_fails.ridgun`: storing an `Int` in an element of a `Real` tensor is a compile error.
- `tests/cases/tensors/real_tensor_literal_and_typed_echo.ridgun`: a tensor literal of `Real`s keeps its values. `echo` and string interpolation show every numeric tensor (variable, function result, slice) with its element type.
- `tests/cases/tensors/tensor_literal_mixing_int_and_real_fails.ridgun`: a tensor literal that mixes `Int` and `Real` is a compile error.
- `tests/cases/tensors/tensor_literal_of_strings_fails.ridgun`: a tensor literal of non-numeric elements is a compile error. The message points to `tensor from list`.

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
- `tests/cases/tensors/gen_tensor_parallel_write_fails.ridgun`: a parallel write (`|| expr -> out[i]`) into a tensor of `String` is a compile error.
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
- `tests/cases/tensors/tensor_sent_to_agent_is_copied.ridgun`: a tensor given to an agent with `ask` (alone, in a tuple, as a function result), given as the initial state, or sent through a channel is a copy. A write on the receiving side never reaches the tensor of the sender.
- `tests/cases/tensors/tensor_in_record_message_fails.ridgun`: a message whose tensor is inside an ADT value is a compile error.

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
- FR-COMP-020 §10 (showing and comparing) → `gen_tensor_of_strings_reads_and_writes.ridgun`, `real_tensor_literal_and_typed_echo.ridgun`, `tensor_literal_mixing_int_and_real_fails.ridgun`
- FR-COMP-020 §11 (parallel writes) → `gen_tensor_parallel_write_fails.ridgun`
- FR-COMP-020 §12 (backends) → partly: the runner builds every case of this TS for LLVM and for the pure x86-64 encoder. No test runs on the ARM64 encoder, Mach-O 64 or PE32+. The requirement says that ARM64 emits placeholders.
- FR-COMP-020 §13 (sending tensors) → partly: `tensor_sent_to_agent_is_copied.ridgun`, `tensor_in_record_message_fails.ridgun`. No test uses a plain `send` to an agent. The compile error is tested for a tensor inside an ADT value only, not inside a list or a record.
- beyond the criteria → `gen_tensor_shape_patterns.ridgun` proves the shape patterns that the Statement names. `gen_tensor_three_dims_fails.ridgun`, `tensor_literal_of_strings_fails.ridgun`, `generic_tensor_written_through_numeric_parameter.ridgun`, `real_tensor_contraction.ridgun` and `tensor_creation_of_any_element_type.ridgun` prove points of the section "Implementation status (0.9.45)" that no numbered requirement states: the limit of two dimensions, the message for a literal of non-numeric elements, writes to a generic tensor through a numeric parameter, `@` on `Real` tensors, and the speed of creation.

## Not covered here (to avoid duplication)
- `Tensor_GPU` element types and the numeric element types of `Tensor`: see TS-COMP-018.
- `Tensor[U8]` and `Tensor[Byte]` as packed bytes, with their own runtime errors: see TS-COMP-022.
- Element-wise operators on numeric tensors, fused loops, packed `U16` and `U32` tensors and words in bytes (the `elementwise_*`, `fused_*`, `packed_*` and `words_*` cases of `tests/cases/tensors/`): see TS-COMP-030 and TS-COMP-031.
- Processor operations on tensors (the `arch_*` and `group_*` cases of `tests/cases/tensors/`): see TS-COMP-034.
- The runtime error when no clause matches, which §8 takes as its model: see TS-COMP-017.
- Sparse tensors (FR-COMP-019): no TS exists for them.
- The two "Open questions" of the requirement (a tensor inside a list on send, replies with a tensor from the state of an agent): no test.

## Tests without a marker that belong here
none

## What a type holds is read from its declaration (1.1.50, FINDINGS A149)
| Test | What it checks |
|---|---|
| `tensors/a_message_whose_type_holds_a_tensor_is_refused_when_the_sender_does_not_name_its_constructor` | A `Board` made by another function, and a `Wrap` whose field is a `Board`, sent to an agent are refused as a `Board` built in place is; up to 1.1.49 both built (errors, context). |
| `agents/a_message_of_a_declared_type_made_elsewhere_reaches_the_agent` (TS-COMP-009) | A message of a type without a tensor made elsewhere is sent and answered on both back ends (result, neighbours, targets). |
