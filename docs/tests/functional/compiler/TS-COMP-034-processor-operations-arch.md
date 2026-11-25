---
id: TS-COMP-034
title: An `arch ::` function gives the same result on the processor instructions and on its portable definition; groups, loops over rows and build errors
level: functional
covers: [FR-COMP-034]
status: automated
automated_in:
  - tests/cases/tensors/arch_aes_block_matches_fips_197.ridgun
  - tests/cases/tensors/arch_by_is_one_two_or_four.ridgun
  - tests/cases/tensors/arch_groups_of_64_bit_elements.ridgun
  - tests/cases/tensors/arch_instruction_only_in_a_variant.ridgun
  - tests/cases/tensors/arch_loop_over_a_flat_tensor_by_rows.ridgun
  - tests/cases/tensors/arch_loop_over_a_flat_tensor_that_is_not_whole_rows_fails.ridgun
  - tests/cases/tensors/arch_loop_over_the_rows_of_a_table.ridgun
  - tests/cases/tensors/arch_needs_a_portable_definition.ridgun
  - tests/cases/tensors/arch_portable_definition.ridgun
  - tests/cases/tensors/arch_sha256_matches_fips_180_4.ridgun
  - tests/cases/tensors/arch_unknown_instruction.ridgun
  - tests/cases/tensors/arch_variant_for_another_processor_fails.ridgun
  - tests/cases/tensors/arch_variant_without_instruction_gives_the_same.ridgun
  - tests/cases/tensors/group_written_with_a_name_in_it_fails.ridgun
  - tests/cases/tensors/group_written_with_its_numbers.ridgun
---
# TS-COMP-034 — Processor operations (`arch ::`)

## Preconditions / fixtures
- The compiler under test: `bin/ridgunc` (or `RIDGUNC=<path>`).
- Run the cases with `sh tests/run-groups.sh tensors`. Each case is built and run with the LLVM back end and with the pure x86-64 encoder.
- `FLAGS=--wasm sh tests/run-groups.sh tensors` runs the same cases on WebAssembly, where every operation takes its portable definition.
- The variants on instructions run only on an x86-64 processor that has them (`sha_ni`, `aes`, `vaes`, `avx512f`) and with the LLVM back end. On another machine the cases run the portable definition and the variants are not exercised.
- `sh tests/runtime/run-arch-functions.sh` builds every `arch_*.ridgun` case that expects an output and runs it twice: as it is, and with `RIDGUN_CPU=2` (the portable definition). That script carries no marker.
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
| `arch_by_is_one_two_or_four.ridgun` | A variant `by 8` does not build, also when its body names no instruction. |
| `group_written_with_a_name_in_it_fails.ridgun` | A name in the list of a group written with its numbers does not build. |

## Expected results (map to acceptance criteria)
- FR-COMP-034 AC-1 → partly: `arch_sha256_matches_fips_180_4.ridgun` gives three digests of FIPS 180-4, in a case and not in a library. Its third message is the one of 448 bits (`abcdbcde...nopq`), not the 896-bit message the criterion names. "With and without `RIDGUN_CPU=2`" is proven by `tests/runtime/run-arch-functions.sh` (no marker).
- FR-COMP-034 AC-2 → not proven by an automated test of this TS. The requirement gives measured times in its section "State"; no test compares with OpenSSL.
- FR-COMP-034 AC-3 → partly: `arch_aes_block_matches_fips_197.ridgun` proves one block of AES-128 with the vector of Appendix B. AES-256 and the vectors of Appendix C are not proven. Both paths: `tests/runtime/run-arch-functions.sh` (no marker).
- FR-COMP-034 AC-4 → partly: `arch_loop_over_the_rows_of_a_table.ridgun` proves the result of a loop of AES-128 over the rows of a table, with and without a `by 4` variant. AES-256, counter mode, "one fused loop" and the time against OpenSSL are not proven.
- FR-COMP-034 AC-5 → not proven by an automated test of this TS; `tests/cases/removed/sha256_builtins_fail.ridgun` (no marker) proves that the SHA-256 builtins are gone. No test searches the compiler for the strings `sha256` and `aes`.
- FR-COMP-034 AC-6 → partly: `arch_sha256_matches_fips_180_4.ridgun` and `arch_aes_block_matches_fips_197.ridgun`, run with `FLAGS=--wasm`. The limits of AC-1 and AC-3 hold here too.
- FR-COMP-034 AC-7 → partly: `arch_variant_without_instruction_gives_the_same.ridgun` and the two-path run of `tests/runtime/run-arch-functions.sh` compare the variant and the portable definition on the fixed inputs of the cases. A test with 1000 random inputs is not here (the requirement leaves it to the library). The rule of `stable test` is proven by `tests/runtime/run-stable.sh` (no marker).
- FR-COMP-034 AC-8 → partly: `arch_unknown_instruction.ridgun` (unknown instruction) and `arch_needs_a_portable_definition.ridgun` (no portable definition). An operand of another shape is proven by `arch_call_with_a_group_of_another_size_fails.ridgun` (no marker). "`ridgunc check` stops with the same message" is proven by `tests/runtime/run-cli.sh` (no marker) for one of the errors. The expected texts of the two marked cases do not show the name of the operation.
- FR-COMP-034 AC-9 → `arch_groups_of_64_bit_elements.ridgun`, on the three targets (vector code with LLVM; WebAssembly with `FLAGS=--wasm`).
- FR-COMP-034 AC-10 → `group_written_with_its_numbers.ridgun`, `group_written_with_a_name_in_it_fails.ridgun`.
- FR-COMP-034 AC-11 → `arch_loop_over_a_flat_tensor_by_rows.ridgun` (the same bytes, the time bound, the memory bound), `arch_loop_over_a_flat_tensor_that_is_not_whole_rows_fails.ridgun`. The time bound is checked with the LLVM back end; the other targets check the result.
- beyond the criteria → `arch_portable_definition.ridgun` proves points 1, 8 and 11 of the Statement (an operation with no variant; group code in ordinary use). `arch_instruction_only_in_a_variant.ridgun`, `arch_variant_for_another_processor_fails.ridgun` and `arch_by_is_one_two_or_four.ridgun` prove build errors of points 6 and 9 that AC-8 does not list.

## Not covered here (to avoid duplication)
- see TS-COMP-031 for element-wise expressions outside an operation, `mulhi`, `clmul`, and bytes read as words.
- see TS-COMP-033 for `siphash13 range`.
- see TS-COMP-035 for `idem ::`.
- The crypto library of the libs repository (SHA-256, AES-256, counter mode, Poly1305, GHASH) is tested in that repository. `tests/runtime/run-dependents.sh` (no marker) builds a program with it through `.stable/deps`.
- arm64 variants are built and not run (FR-COMP-034, "Not in scope").

## Tests without a marker that belong here
- `tests/runtime/run-arch-functions.sh` → FR-COMP-034 AC-1, AC-3 and AC-7 (each case on the processor and with `RIDGUN_CPU=2`).
- `tests/cases/tensors/arch_call_with_a_group_of_another_size_fails.ridgun` → FR-COMP-034 AC-8 (an operand of another shape; the message names the operation).
- `tests/cases/tensors/arch_result_that_is_not_a_group_fails.ridgun` → FR-COMP-034 AC-8, partly (a result that is not a group stops the build; the message names the operation). Point 9 of the Statement.
- `tests/cases/removed/sha256_builtins_fail.ridgun` → FR-COMP-034 AC-5 (the builtins are gone; the message names the library).
- `tests/cases/strict/arch_and_idem_functions_pass_strict_mode.ridgun` → beyond the criteria: `--strict` reads an `arch ::` declaration as the build does. Also listed in TS-COMP-035.
- `tests/cases/removed/cpu_op_declaration_fails.ridgun` → beyond the criteria: `cpu op ::` does not build and the message names `arch ::` (first line of the Statement; ADR-0017). Its source line names no requirement.
- `tests/runtime/run-cli.sh` → FR-COMP-034 AC-8, the part "`ridgunc check` stops with the same message". The script also checks things of other requirements.
- `tests/runtime/run-stable.sh` → FR-COMP-034 AC-7, the part "`stable test` fails for an operation with a variant and no test". The script also checks things of FR-TOOL requirements.
- `tests/toolchain/so_refuses_arch_and_idem_errors.sh` → FR-COMP-034 AC-8, partly (`ridgunc build --so` stops on the same errors). Also FR-COMP-035.
