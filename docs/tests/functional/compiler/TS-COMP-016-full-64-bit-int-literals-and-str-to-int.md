---
id: TS-COMP-016
title: "`Int` literals and `str to int` keep all 64 bits; a literal out of range is a compile error"
level: functional
covers: [FR-COMP-016]
status: automated
automated_in:
  - tests/cases/strings/a_number_below_zero_is_of_no_character.ridgun
  - tests/cases/strings/a_number_that_is_of_no_character_stops_the_run.ridgun
  - tests/cases/literals/numbers.ridgun
  - tests/cases/literals/rg113_decimal_literal_out_of_range_fails.ridgun
  - tests/cases/literals/rg113_hex_literal_over_64_bits_fails.ridgun
  - tests/cases/literals/rg113_int64_literals.ridgun
  - tests/cases/literals/rg113_int_min_magnitude_needs_unary_minus.ridgun
  - tests/cases/literals/rg113_unit_suffix_overflow_fails.ridgun
  - tests/cases/strings/rg113_str_to_int_64bit.ridgun
---
# TS-COMP-016 — Full 64-bit `Int` literals and `str to int`

## Preconditions / fixtures
- The compiler `bin/ridgunc` (or the one named by `RIDGUNC`).
- The LLVM tools for the LLVM path. The runner builds each case for LLVM and for the pure x86-64 encoder.
- Run: `sh tests/run-groups.sh literals strings`. For WebAssembly: `FLAGS=--wasm sh tests/run-groups.sh literals strings`.

## Steps / inputs
| Test file | What it checks |
|---|---|
| `tests/cases/literals/rg113_int64_literals.ridgun` | Literals from 2^62 up, the `Int` maximum, the `Int` minimum written with a unary minus, hexadecimal bit patterns and literal patterns have their exact value. |
| `tests/cases/literals/rg113_decimal_literal_out_of_range_fails.ridgun` | The decimal literal `9223372036854775808` stops the build with the range message. |
| `tests/cases/literals/rg113_int_min_magnitude_needs_unary_minus.ridgun` | `9223372036854775808` after a binary minus stops the build with the range message. |
| `tests/cases/literals/rg113_hex_literal_over_64_bits_fails.ridgun` | A hexadecimal literal with 17 significant digits stops the build with the range message. |
| `tests/cases/literals/rg113_unit_suffix_overflow_fails.ridgun` | `9000000000_GB` stops the build with the range message. |
| `tests/cases/strings/rg113_str_to_int_64bit.ridgun` | `str to int` gives every 64-bit value, keeps its parsing rules, gives `0` for text that is not a number or does not fit, and gives the same results through `map`. |

## Expected results (map to acceptance criteria)
- FR-COMP-016 AC-1 → `rg113_int64_literals.ridgun`
- FR-COMP-016 AC-2 → `rg113_decimal_literal_out_of_range_fails.ridgun`, `rg113_int_min_magnitude_needs_unary_minus.ridgun`, `rg113_hex_literal_over_64_bits_fails.ridgun`, `rg113_unit_suffix_overflow_fails.ridgun`. Each case expects the text `integer literal '<text>' is out of range for Int`. No case checks the end of the message (`in function '<name>'`).
- FR-COMP-016 AC-3 → `rg113_str_to_int_64bit.ridgun`
- beyond the criteria → the runner builds each case for LLVM and for the pure x86-64 encoder, so the criteria hold on these two backends. The Statement also names the ARM64 encoder, Mach-O 64 and PE32+; no test of this TS runs on them.

## Not covered here (to avoid duplication)
- The older literal forms (negative numbers, digit separators, `_KB`, `_MB`, `_GB` below the limit): see `tests/cases/literals/numbers.ridgun` in the last section.
- The memory behaviour of values that do not fit an immediate `Int` (FR-COMP-011): see TS-COMP-011.
- The `_ms`, `_s` and `_min` suffixes: no test of this TS uses them.

## Tests that got the marker on 2026-11-25
These files proved a criterion of this TS, or a point of its requirement, and carried no marker. They carry `@tests TS-COMP-016` now and are in `automated_in`. What each one proves, as it was written when the list was made:

- `tests/cases/literals/numbers.ridgun` → FR-COMP-016 Statement §1 (digit separators and unit suffixes keep their meaning). No acceptance criterion states this, and the file names no requirement. It is a candidate only.
