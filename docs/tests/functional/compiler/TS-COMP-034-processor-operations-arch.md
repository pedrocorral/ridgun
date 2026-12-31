---
id: TS-COMP-034
title: An `arch ::` function gives the same result on the processor instructions and on its portable definition; groups, loops over rows and build errors
level: functional
covers: [FR-COMP-034]
status: automated
automated_in:
  - tests/cases/functions/a_call_inside_a_function_of_any_type_finds_the_function_of_each_type.ridgun
  - tests/cases/functions/a_call_no_type_could_fit_does_not_build_though_nothing_calls_it.ridgun
  - tests/cases/functions/a_function_of_any_type_gives_what_two_functions_of_one_name_both_give.ridgun
  - tests/cases/functions/a_function_opened_in_a_recursion_leaves_a_level_the_room_it_had.ridgun
  - tests/cases/functions/a_recursion_through_a_last_call_keeps_the_room_of_a_level.ridgun
  - tests/cases/functions/a_result_a_signature_writes_and_one_copy_does_not_give_does_not_build.ridgun
  - tests/cases/functions/an_operator_inside_a_function_of_any_type_is_that_of_each_type.ridgun
  - tests/cases/functions/an_operator_no_type_asked_has_does_not_build.ridgun
  - tests/cases/functions/copies_that_would_have_no_end_do_not_build.ridgun
  - tests/cases/functions/copies_whose_sizes_grow_up_to_one_declared_are_built.ridgun
  - tests/cases/functions/copies_whose_sizes_grow_without_end_do_not_build.ridgun
  - tests/cases/functions/function_values_made_one_from_another_in_a_recursion_leave_a_level_the_room_it_had.ridgun
  - tests/cases/functions/two_functions_of_one_name_in_one_file_are_each_built_and_called.ridgun
  - tests/cases/tensors/a_map_along_rows_of_a_function_that_calls_an_operation_gives_what_the_round_by_hand_gives.ridgun
  - tests/cases/tensors/a_map_over_no_row_has_every_axis_its_type_writes.ridgun
  - tests/cases/tensors/a_round_takes_a_turn_by_the_only_variant_there_is_and_a_chain_does_not.ridgun
  - tests/cases/tensors/arch_by_no_group_fails.ridgun
  - tests/cases/tensors/arch_turns_of_three_and_of_eight_rows_give_the_rows_one_by_one.ridgun
  - tests/cases/tensors/arch_turns_written_by_256_and_by_1024_rows_give_the_rows_one_by_one.ridgun
  - tests/cases/tensors/copies_for_several_rows_of_an_operation_that_ends_on_another_end_on_it.ridgun
  - tests/cases/tensors/group_of_more_lanes_than_the_registers_hold.ridgun
  - tests/cases/tensors/group_written_with_values_the_build_does_not_know.ridgun
  - tests/cases/tensors/rows_of_sizes_whose_product_passes_a_word_hold_no_element.ridgun
  - tests/cases/tensors/rows_whose_elements_pass_a_word_fit_no_tensor.ridgun
  - tests/cases/removed/cpu_op_declaration_fails.ridgun
  - tests/cases/removed/sha256_builtins_fail.ridgun
  - tests/cases/strict/arch_and_idem_functions_pass_strict_mode.ridgun
  - tests/cases/tensors/arch_aes_block_matches_fips_197.ridgun
  - tests/cases/tensors/arch_call_with_a_group_of_another_size_fails.ridgun
  - tests/cases/tensors/arch_counter_loop_with_a_group_that_stays.ridgun
  - tests/cases/tensors/arch_groups_of_64_bit_elements.ridgun
  - tests/cases/tensors/arch_instruction_only_in_a_variant.ridgun
  - tests/cases/tensors/arch_loop_over_a_flat_tensor_by_rows.ridgun
  - tests/cases/tensors/arch_loop_over_a_flat_tensor_that_is_not_whole_rows_fails.ridgun
  - tests/cases/tensors/arch_loop_over_the_rows_of_a_table.ridgun
  - tests/cases/tensors/arch_needs_a_portable_definition.ridgun
  - tests/cases/tensors/arch_portable_definition.ridgun
  - tests/cases/tensors/arch_result_that_is_not_a_group_fails.ridgun
  - tests/cases/tensors/arch_sha256_matches_fips_180_4.ridgun
  - tests/cases/tensors/arch_unknown_instruction.ridgun
  - tests/cases/tensors/arch_variant_for_another_processor_fails.ridgun
  - tests/cases/tensors/arch_variant_without_instruction_gives_the_same.ridgun
  - tests/cases/tensors/group_written_with_its_numbers.ridgun
  - tests/runtime/run-arch-functions.sh
  - tests/runtime/run-arch-wide-turns.sh
  - tests/runtime/run-cli.sh
  - tests/runtime/run-dependents.sh
  - tests/runtime/run-stable.sh
  - tests/toolchain/so_refuses_arch_and_idem_errors.sh
  - tests/cases/tensors/a_group_read_at_a_width_its_bytes_do_not_fill_fails.ridgun
---
# TS-COMP-034 — Processor operations (`arch ::`)

## Preconditions / fixtures
- The compiler under test: `bin/ridgunc` (or `RIDGUNC=<path>`).
- Run the cases with `sh tests/run-groups.sh tensors`. Each case is built and run with the LLVM back end and with the pure x86-64 encoder.
- `FLAGS=--wasm sh tests/run-groups.sh tensors` runs the same cases on WebAssembly, where every operation takes its portable definition.
- The variants on instructions run only on an x86-64 processor that has them (`sha_ni`, `aes`, `vaes`, `avx512f`) and with the LLVM back end. On another machine the cases run the portable definition and the variants are not exercised.
- `sh tests/runtime/run-arch-functions.sh` builds every `arch_*.ridgun` case that expects an output and runs it twice: as it is, and with `RIDGUN_CPU=2` (the portable definition). That script carries the marker of this TS.
- `sh tests/runtime/run-arch-wide-turns.sh` and `sh tests/runtime/run-dependents.sh` run from the repository root (`RIDGUNC=<path>`). `run-dependents.sh` needs the libs repository (`LIBS=<path>`, default `../libs`) and has bounds of time measured on one machine.
- `arch_loop_over_a_flat_tensor_by_rows.ridgun` has a bound of memory (`max-rss-mb: 60`) and compares two times inside the program. The other cases check results or errors. The level of the TS is `functional`.

## Steps / inputs
All paths are under `tests/cases/tensors/`.

### The portable definition and the variants
| Test file | What it checks |
|---|---|
| `arch_portable_definition.ridgun` | An `arch ::` function with only a portable definition is an ordinary function: `group pick`, `group pick two`, `group as u32`, a row of a table as a group, a table read and a row write. |
| `arch_variant_without_instruction_gives_the_same.ridgun` | A variant that names no instruction is taken on x64 and gives what the portable definition gives. |
| `arch_sha256_matches_fips_180_4.ridgun` | SHA-256 written with processor operations (a round, four rounds, the message schedule, a block) and a loop over the rows of the message gives three digests of FIPS 180-4. |
| `arch_aes_block_matches_fips_197.ridgun` | AES-128 written with processor operations (a round, the last round, a block) gives the cipher text of FIPS 197 Appendix B. |

### Groups
| Test file | What it checks |
|---|---|
| `arch_groups_of_64_bit_elements.ridgun` | An operation on `Tensor[U64 * n]`: the element-wise operators, `mulhi`, `clmul`, `clmulhi`, `group as u64`, `group as u8` and `group pick` give what the operators give on single numbers. |
| `group_written_with_its_numbers.ridgun` | `group u8`, `group u16`, `group u32`, `group u64` with their numbers: a constant in an operation, a tensor in ordinary code. A number wider than the element is cut. An operation without parameters gives the start state of SHA-256. `group as` and `group pick` work in ordinary code. |

### Loops over the rows of a table
| Test file | What it checks |
|---|---|
| `arch_loop_over_the_rows_of_a_table.ridgun` | A function that repeats AES-128 over 253 rows and writes a row each time gives the cipher text of FIPS 197 in every row, with a `by 4` variant and without one. |
| `arch_loop_over_a_flat_tensor_by_rows.ridgun` | The same kind of loop on a tensor of one dimension reads and writes the same bytes as on a table of two dimensions, for rows of bytes and rows of 64-bit elements. It takes no more than the time of the table plus a half and 40 ms. The memory does not grow with the calls. |
| `arch_loop_over_a_flat_tensor_that_is_not_whole_rows_fails.ridgun` | A tensor of one dimension that is not whole rows stops the program with a message and exit status 1. |

### Errors at build time
| Test file | What it checks |
|---|---|
| `arch_unknown_instruction.ridgun` | A variant names an instruction the compiler does not have (`aesnc`). The message says the instruction and the processor. |
| `arch_instruction_only_in_a_variant.ridgun` | `cpu <instruction>` in the portable definition does not build. |
| `arch_needs_a_portable_definition.ridgun` | Variants with no portable definition do not build. |
| `arch_variant_for_another_processor_fails.ridgun` | A variant `on mips` does not build, also when its body names no instruction. |
| `arch_by_no_group_fails.ridgun` | A variant `by 0` does not build, also when its body names no instruction. |
| `arch_turns_of_three_and_of_eight_rows_give_the_rows_one_by_one.ridgun` | With variants `by 3` and `by 8`, a loop over 0 to 29 rows gives what the portable definition alone gives. |
| `group_written_with_values_the_build_does_not_know.ridgun` | The items of a group are names, sums and reads; each is cut to the element, and a value past the element gives the same written and computed. |
| `group_of_more_lanes_than_the_registers_hold.ridgun` | Groups of 100 and 70 elements are written, picked from, given to an operation, read at another width and back; a write into the one read back leaves the other. |

### Added on 2026-11-25
| Test file | What it checks |
|---|---|
| `arch_counter_loop_with_a_group_that_stays.ridgun` | A loop over rows with a group that stays (the first 12 bytes of the counter block) and a number that goes up with the row (the counter) gives AES-128 in counter mode, the values of OpenSSL: rows 0 and 3 of a turn of four, row 4, and the rows 253 and 254 taken one at a time; with the variant of four blocks, with the variant of one block and with the portable definition. |
| `tests/runtime/run-arch-wide-turns.sh` | An operation whose portable definition, `on x64 by 4` variant and `on x64` variant give three different results on purpose. In a loop of ten rows with a group that stays and a number that goes up with the row, rows 0 to 7 have the result of the `by 4` variant and rows 8 and 9 the result of the variant of one row, each with its own row and number. With `RIDGUN_CPU=2` every row has the portable result. A loop whose group goes round (each row needs the one before) takes one row at a time. |
| `tests/runtime/run-dependents.sh` | A program that takes the crypto library of the libs repository as a bundle in `.stable/deps`: the processor units of its `arch ::` functions are in the IR, SHA-256 of `abc` is right, SHA-256 and HMAC run inside their bounds of time, and a build and a check with `--strict` stay near the memory and the time of the plain ones. |

### Added on 2026-12-12 (1.1.48, FINDINGS A142, A145, A146)
| Test file | What it checks |
|---|---|
| `arch_an_error_in_the_portable_definition_has_its_place.ridgun` | An error in the second clause of a portable definition has the place of its expression (errors, context). |
| `arch_an_error_in_a_variant_has_its_place_and_its_name.ridgun` | An error in a variant has its place, and the message names "variant 1 of the function 'mix'", not `mix_cpuvariant_v1` (errors, context). |
| `arch_an_error_before_an_instruction_keeps_its_column.ridgun` | A token before `cpu <instruction>` on its line keeps its own column: the newline of the line loses the place of the instruction, which became one name with `cpu` (errors, neighbours). |
| `arch_a_block_in_a_variant_has_the_places_of_its_lines.ridgun` | An error in a block of a variant has the place of its line (errors, context). |
| `arch_without_a_portable_definition_is_said_at_its_declaration.ridgun` | An operation without a portable definition is said at its `arch ::` line and in its own name (errors, context). |
| `arch_variants_written_in_blocks_give_their_values.ridgun` | A portable definition of two clauses and a variant whose body is a block of two lines give the same values, on both back ends (result, targets). |
| `arch_a_check_of_a_variant_is_said_at_its_clause.ridgun` | The check of the second variant (an instruction the compiler does not have) is said at the line of that variant, in "variant 2 of the function 'mix'" (errors, context; FINDINGS A146). |
| `arch_an_error_in_the_code_of_an_operation_is_said_in_the_function_that_holds_it.ridgun` | An error found while the code is written is held by the function whose body holds it (`wrong`), not by the operation it names (`twice`) (errors, neighbours; A146). |
| `tests/runtime/run-cli.sh` (A146 block) | A call of `net` in a lambda on wasm32 is said at the function that holds the lambda; the check of a variant is said at its clause by `check` and by `build --so` (errors, targets, context). |
| `tests/runtime/run-parse-time.sh` (block 20) | 200 and 400 `arch ::` functions with a variant whose body is a block: the phase "parse" and the peak memory of the build stay within the bounds of the script, and the program prints the total (speed, memory, result). Measured on 2026-12-12: 1.1.48 307/156 ms and 166/109 MB, 1.1.47 301/148 ms and 167/109 MB. |

## Expected results (map to acceptance criteria)
- FR-COMP-034 AC-1 → partly: `arch_sha256_matches_fips_180_4.ridgun` gives three digests of FIPS 180-4, in a case and not in a library. Its third message is the one of 448 bits (`abcdbcde...nopq`), not the 896-bit message the criterion names. "With and without `RIDGUN_CPU=2`" is proven by `tests/runtime/run-arch-functions.sh`.
- FR-COMP-034 AC-2 → not proven by an automated test of this TS. The requirement gives measured times in its section "State"; no test compares with OpenSSL.
- FR-COMP-034 AC-3 → partly: `arch_aes_block_matches_fips_197.ridgun` proves one block of AES-128 with the vector of Appendix B. AES-256 and the vectors of Appendix C are not proven. Both paths: `tests/runtime/run-arch-functions.sh`.
- FR-COMP-034 AC-4 → partly: `arch_loop_over_the_rows_of_a_table.ridgun` proves the result of a loop of AES-128 over the rows of a table, with and without a `by 4` variant. AES-256, counter mode, "one fused loop" and the time against OpenSSL are not proven.
- FR-COMP-034 AC-5 → partly: `tests/cases/removed/sha256_builtins_fail.ridgun` proves that the SHA-256 builtins are gone and that the message names the library. No test searches the compiler for the strings `sha256` and `aes`.
- FR-COMP-034 AC-6 → partly: `arch_sha256_matches_fips_180_4.ridgun` and `arch_aes_block_matches_fips_197.ridgun`, run with `FLAGS=--wasm`. The limits of AC-1 and AC-3 hold here too.
- FR-COMP-034 AC-7 → partly: `arch_variant_without_instruction_gives_the_same.ridgun` and the two-path run of `tests/runtime/run-arch-functions.sh` compare the variant and the portable definition on the fixed inputs of the cases. A test with 1000 random inputs is not here (the requirement leaves it to the library). The rule of `stable test` is proven by `tests/runtime/run-stable.sh`.
- FR-COMP-034 AC-8 → partly: `arch_unknown_instruction.ridgun` (unknown instruction) and `arch_needs_a_portable_definition.ridgun` (no portable definition). An operand of another shape is proven by `arch_call_with_a_group_of_another_size_fails.ridgun`, whose message names the operation. "`ridgunc check` stops with the same message" is proven by `tests/runtime/run-cli.sh` for one of the errors. The expected texts of the first two cases do not show the name of the operation.
- FR-COMP-034 AC-9 → `arch_groups_of_64_bit_elements.ridgun`, on the three targets (vector code with LLVM; WebAssembly with `FLAGS=--wasm`).
- FR-COMP-034 AC-10 → `group_written_with_its_numbers.ridgun`, `group_written_with_values_the_build_does_not_know.ridgun`, `group_of_more_lanes_than_the_registers_hold.ridgun`.
- FR-COMP-034 AC-11 → `arch_loop_over_a_flat_tensor_by_rows.ridgun` (the same bytes, the time bound, the memory bound), `arch_loop_over_a_flat_tensor_that_is_not_whole_rows_fails.ridgun`. The time bound is checked with the LLVM back end; the other targets check the result.
- FR-COMP-034 AC-12 → `tests/runtime/run-arch-wide-turns.sh`: an operation whose portable definition, `on x64 by 4` variant and `on x64` variant give three different results on purpose; in a loop over ten rows with a group that stays and a number that goes up with the row, rows 0 to 7 print the result of the `by 4` variant and rows 8 and 9 the result of the variant of one row, each with the elements and the number of its own row; a loop whose group goes round prints the result of the variant of one row in every row; with `RIDGUN_CPU=2` every row is the portable result, and the two variants of the script name no instruction. The script builds with the default (LLVM) back end only. `arch_counter_loop_with_a_group_that_stays.ridgun`: AES-128 in counter mode written that way gives the blocks of `openssl enc -aes-128-ecb` for rows 0, 3, 4, 253 and 254, with the variant of four blocks, with the variant of one block and with the portable definition. The case cannot show which variant ran (each gives the right block); the script shows that.
- beyond the criteria → `arch_portable_definition.ridgun` proves points 1, 8 and 11 of the Statement (an operation with no variant; group code in ordinary use). `arch_instruction_only_in_a_variant.ridgun`, `arch_variant_for_another_processor_fails.ridgun` and `arch_by_no_group_fails.ridgun` prove build errors of points 6 and 9 that AC-8 does not list.
- beyond the criteria → `tests/runtime/run-dependents.sh`: the variants of an `arch ::` function are kept when the function comes from a library bundle in `.stable/deps`, and the program is as fast as the variant makes it (up to 1.0.58 the variants of a bundle were dropped). No criterion of FR-COMP-034 states it; its criteria AC-1 to AC-4 speak of the library, which is tested in the libs repository. The checks of the script on `--strict` (memory and time of a build and a check) belong to no requirement.

## Not covered here (to avoid duplication)
- 1.1.48 (A142): the places of the two lines of the marker of `idem ::` and of `arch ::` with a portable definition are not shown by a case: no error is held by a marker that has a portable definition (its body is a number). The marker without a portable definition is: `arch_without_a_portable_definition_is_said_at_its_declaration.ridgun`.
- 1.1.48 (A146): an error of the code of a loop over rows (held by its unit) has no case of its own; the holder is given the same way as for an operation (`cpu unit ir`).
- see TS-COMP-031 for element-wise expressions outside an operation, `mulhi`, `clmul`, and bytes read as words.
- see TS-COMP-033 for `siphash13 range`.
- see TS-COMP-035 for `idem ::`.
- The crypto library of the libs repository (SHA-256, AES-256, counter mode, Poly1305, GHASH) is tested in that repository. `tests/runtime/run-dependents.sh` builds a program with it through `.stable/deps` and checks one digest and bounds of time.
- arm64 variants are built and not run (FR-COMP-034, "Not in scope").

## Tests that got the marker on 2026-11-25
These files proved a criterion of this TS, or a point of its requirement, and carried no marker. They carry `@tests TS-COMP-034` now and are in `automated_in`. What each one proves, as it was written when the list was made:

- `tests/runtime/run-arch-functions.sh` → FR-COMP-034 AC-1, AC-3 and AC-7 (each case on the processor and with `RIDGUN_CPU=2`).
- `tests/cases/tensors/arch_call_with_a_group_of_another_size_fails.ridgun` → FR-COMP-034 AC-8 (an operand of another shape; the message names the operation).
- `tests/cases/tensors/arch_result_that_is_not_a_group_fails.ridgun` → FR-COMP-034 AC-8, partly (a result that is not a group stops the build; the message names the operation). Point 9 of the Statement.
- `tests/cases/removed/sha256_builtins_fail.ridgun` → FR-COMP-034 AC-5 (the builtins are gone; the message names the library).
- `tests/cases/strict/arch_and_idem_functions_pass_strict_mode.ridgun` → beyond the criteria: `--strict` reads an `arch ::` declaration as the build does. Also listed in TS-COMP-035.
- `tests/cases/removed/cpu_op_declaration_fails.ridgun` → beyond the criteria: `cpu op ::` does not build and the message names `arch ::` (first line of the Statement; ADR-0017). Its source line names no requirement.
- `tests/runtime/run-cli.sh` → FR-COMP-034 AC-8, the part "`ridgunc check` stops with the same message". The script also checks things of other requirements: among them that `--timings` ends with the peak of the compiler alone, the measure of memory of the checks of TS-COMP-013 (FINDINGS E80): for the pure x86-64 encoder the peak the kernel gives for the run, to 1 MB, and with LLVM no more than it; without `--timings` no such line.
- `tests/runtime/run-stable.sh` → FR-COMP-034 AC-7, the part "`stable test` fails for an operation with a variant and no test". The script also checks things of FR-TOOL requirements.
- `tests/toolchain/so_refuses_arch_and_idem_errors.sh` → FR-COMP-034 AC-8, partly (`ridgunc build --so` stops on the same errors). Also FR-COMP-035.
- `tests/runtime/run-dependents.sh` → beyond the criteria (an `arch ::` function of a bundle keeps its variants). Its header names no requirement.
- `tests/cases/tensors/arch_counter_loop_with_a_group_that_stays.ridgun` and `tests/runtime/run-arch-wide-turns.sh` were written on 2026-11-25 with their marker (FR-COMP-034 point 6, AC-12).
