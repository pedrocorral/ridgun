---
id: TS-COMP-022
title: A `Tensor[U8]` stores packed bytes and is the type of binary data for strings, files, CRC-32 and system calls
level: functional
covers: [FR-COMP-022]
status: automated
automated_in:
  - tests/cases/tensors/a_packed_tensor_in_a_list_shows_its_elements.ridgun
  - tests/cases/perf/bytes_crc32_and_conversions.ridgun
  - tests/cases/runtime/sys_call_numbers_buffers_and_errors.ridgun
  - tests/cases/tensors/bytes_are_a_packed_tensor_u8.ridgun
  - tests/cases/tensors/sys_call_takes_a_tensor_as_its_buffer.ridgun
  - tests/cases/tensors/bytes_crc32_range_out_of_bounds_fails.ridgun
  - tests/cases/tensors/bytes_from_list.ridgun
  - tests/cases/tensors/bytes_from_list_out_of_range_fails.ridgun
  - tests/cases/tensors/bytes_in_constructor_pattern.ridgun
  - tests/cases/tensors/bytes_read_from_a_pipe.ridgun
  - tests/cases/tensors/bytes_shape_pattern_without_name.ridgun
  - tests/cases/tensors/bytes_u8_is_not_a_tensor_of_int_fails.ridgun
  - tests/cases/tensors/bytes_u8_matrix_product_fails.ridgun
  - tests/cases/tensors/bytes_u8_write_out_of_range_fails.ridgun
---
# TS-COMP-022 — Bytes are a packed one-dimensional `Tensor[U8]`

FR-COMP-022 has no section "Acceptance Criteria". This TS maps the tests to the numbered items of its section "Requirements" (§1 to §10).

Eleven tests are functional. `bytes_crc32_and_conversions.ridgun` is a performance test: it has a time limit (`max-ms: 1500`).

## Preconditions / fixtures
- The compiler `bin/ridgunc` (or the one named by `RIDGUNC`).
- A Linux x86-64 host: the cases call Linux system calls by number, read a procfs file, read from a pipe and write files in `/tmp`.
- The LLVM tools for the LLVM path. The runner builds each case for LLVM and for the pure x86-64 encoder.
- A machine that is not loaded and about 100 MB of free memory, for the performance case. Do not run the group under `nice`.
- Run: `sh tests/run-groups.sh tensors runtime perf`.

## Steps / inputs
### Storage, elements and typing
- `tests/cases/tensors/bytes_are_a_packed_tensor_u8.ridgun`: one program for the whole type. Reads give 0..255 and writes are in place. It also uses shape patterns, `echo`, `tensor to list`, `==`, `tensor from str` and `tensor to str`, `write bytes` and `read bytes` (also `write bytes` with a list of `Int`), `crc32 range` on a `String` and on a tensor (also in two parts) and `sys write from`.
- `tests/cases/tensors/sys_call_takes_a_tensor_as_its_buffer.ridgun`: `sys call` of `clock_gettime` with a tensor of 16 bytes as its buffer answers 0 and writes the seconds into it. It was part of the case above until 2026-12-01; it is a case of its own, marked `-- needs-processes`, so that WebAssembly (no raw system calls, FR-COMP-026 point 7) still runs the rest.
- `tests/cases/tensors/bytes_u8_write_out_of_range_fails.ridgun`: a write of an `Int` outside 0..255 stops the program with `runtime error: U8 element out of 0..255` and exit status 1.
- `tests/cases/tensors/bytes_in_constructor_pattern.ridgun`: a `Tensor[U8]` bound inside a constructor, a list cons or `Some` in a parameter pattern is read by bytes.
- `tests/cases/tensors/bytes_shape_pattern_without_name.ridgun`: a shape pattern binds the real dimensions also when the tensor is `_` or has no name.
- `tests/cases/tensors/bytes_u8_is_not_a_tensor_of_int_fails.ridgun`: a `Tensor[U8]` given where a `Tensor[Int]` is expected is a compile error.
- `tests/cases/tensors/bytes_u8_matrix_product_fails.ridgun`: the matrix product of byte tensors is a compile error.

### Conversions
- `tests/cases/tensors/bytes_from_list.ridgun`: `tensor u8 from list` makes a `Tensor[U8]` with the given bytes.
- `tests/cases/tensors/bytes_from_list_out_of_range_fails.ridgun`: `tensor u8 from list` stops the program when a value is outside 0..255, with the message of an element write.

### Files and system calls
- `tests/cases/tensors/bytes_read_from_a_pipe.ridgun`: `read bytes` reads every byte of a file without a size: a pipe (read once) and a procfs file.
- `tests/cases/runtime/sys_call_numbers_buffers_and_errors.ridgun`: `sys call` passes up to six `Int` arguments, or a `Tensor[U8]` as the address of its bytes, and gives `-errno` on failure. The answers match the dedicated builtins.

### CRC-32
- `tests/cases/tensors/bytes_crc32_range_out_of_bounds_fails.ridgun`: `crc32 range` outside the data stops the program with `runtime error: crc32 range: range out of bounds` and exit status 1.

### Speed
- `tests/cases/perf/bytes_crc32_and_conversions.ridgun`: `crc32 range` over 100 MB, 1 000 000 conversions of 4 bytes to a `String` and 10 000 000 byte reads end in under 1 500 ms in total.

## Expected results (map to acceptance criteria)
- FR-COMP-020 §10 for packed tensors (1.1.56, FINDINGS A52) → `a_packed_tensor_in_a_list_shows_its_elements` (result, targets: a Tensor[U8] and a Tensor[U16] in a List and a tuple show their elements, on llvm and x86_64-elf).
- FR-COMP-022 §1 (packed storage) → partly: `bytes_are_a_packed_tensor_u8.ridgun`, `bytes_u8_is_not_a_tensor_of_int_fails.ridgun`, `bytes_shape_pattern_without_name.ridgun`. The tests prove the behaviour of a byte tensor and that it is a type of its own. The buffer cases (`sys call` in `sys_call_takes_a_tensor_as_its_buffer.ridgun`, files) work only if the bytes are contiguous. `bytes_shape_pattern_without_name.ridgun` also has a `U8` tensor of two dimensions. No test measures the size of the storage.
- FR-COMP-022 §2 (element values) → `bytes_are_a_packed_tensor_u8.ridgun`, `bytes_u8_write_out_of_range_fails.ridgun`, `bytes_in_constructor_pattern.ridgun`. No test proves that a write makes no allocation.
- FR-COMP-022 §3 (conversions with `String`) → partly: `bytes_are_a_packed_tensor_u8.ridgun`, `bytes_from_list.ridgun`, `bytes_from_list_out_of_range_fails.ridgun`. They prove the results and the runtime error. No test counts the allocations or the copies of a conversion.
- FR-COMP-022 §4 (files) → `bytes_are_a_packed_tensor_u8.ridgun` (`write bytes` and `read bytes` with a tensor, `write bytes` with a list of `Int`), `bytes_read_from_a_pipe.ridgun` (a pipe and a procfs file). A terminal is not tested.
- FR-COMP-022 §5 (file descriptors) → partly: `bytes_are_a_packed_tensor_u8.ridgun` calls `sys write from`. No test in `tests/` or `src/test/` calls `sys read into`.
- FR-COMP-022 §6 (system calls with buffers) → `sys_call_numbers_buffers_and_errors.ridgun`, `bytes_are_a_packed_tensor_u8.ridgun`
- FR-COMP-022 §7 (hashes, removed in 1.0.56) → not proven by an automated test of this TS. The removal belongs to FR-COMP-034 AC-5. `tests/cases/removed/sha256_builtins_fail.ridgun` (TS-COMP-034) checks it.
- FR-COMP-022 §8 (CRC-32) → `bytes_are_a_packed_tensor_u8.ridgun` (the value `3421780262` for `"123456789"`, the same value in two parts, a tensor as data), `bytes_crc32_range_out_of_bounds_fails.ridgun`
- FR-COMP-022 §9 (speed) → partly: `bytes_crc32_and_conversions.ridgun`. The limit of the case is 1 500 ms for the whole program, which also does 10 000 000 byte reads. The requirement gives 0.5 s for the CRC and 1 s for the conversions. The case does not time each part alone.
- FR-COMP-022 §10 (backends) → partly: the runner builds every case for LLVM and for the pure x86-64 encoder. No test proves that the two use one runtime routine, and no test runs on ARM64.
- beyond the criteria → `bytes_u8_matrix_product_fails.ridgun` and `bytes_u8_is_not_a_tensor_of_int_fails.ridgun` prove two rules of the section "Typing" of the requirement. `sys_call_numbers_buffers_and_errors.ridgun` also proves `sys call` with `Int` arguments and `-errno` (FR-COMP-007); this TS does not claim a criterion of FR-COMP-007.

## Not covered here (to avoid duplication)
- Tensors of the other element types, shape patterns in general and bounds errors: see TS-COMP-020.
- The numeric element types and `Tensor_GPU`: see TS-COMP-018.
- The system builtins of FR-COMP-007 other than `sys call`: not here. They are in TS-COMP-005 (the unit suite `test lib and plugins.ridgun`); TS-COMP-007 is about names.
- SHA-256 as a processor operation: see TS-COMP-034. The removal of the SHA-256 builtins is checked by `tests/cases/removed/sha256_builtins_fail.ridgun`, which carries the marker of TS-COMP-034 and names FR-COMP-034 AC-5.
- Packed `U16` and `U32` tensors and words read from bytes: see TS-COMP-031.
- The clocks: see TS-COMP-023.
- The other compile errors of the section "Typing" (element-wise and bitwise operators, row and column slices, maps over a `Tensor[U8]`, an expression that must first be bound to a variable): no test of this TS.
- `read_file` and `write_file` on every byte value (`tests/cases/files/write_then_read_bytes.ridgun`): they are the `String` forms, not `Tensor[U8]`.

## Tests without a marker that belong here
none
