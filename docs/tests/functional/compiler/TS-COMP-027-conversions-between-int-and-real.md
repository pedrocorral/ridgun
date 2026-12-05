---
id: TS-COMP-027
title: The five conversions between Int and Real give the stated values and saturate; an Int is not a Real without a conversion
level: functional
covers: [FR-COMP-027]
status: automated
automated_in:
  - tests/cases/numbers/int_and_real_convert_both_ways.ridgun
  - tests/cases/numbers/int_is_not_a_real_without_a_conversion.ridgun
  - tests/cases/numbers/a_real_literal_takes_an_exponent.ridgun
  - tests/cases/numbers/a_real_too_big_or_too_small_for_six_decimals_is_written_with_its_exponent.ridgun
  - tests/cases/numbers/a_real_written_with_its_exponent_a_million_times_leaves_no_block.ridgun
---
# TS-COMP-027 — Conversions between `Int` and `Real`

## Preconditions / fixtures
- The compiler under test: `bin/ridgunc` (or `RIDGUNC=<path>`).
- Run the cases with `sh tests/run-groups.sh numbers`. Each case is built and run with the LLVM back end and with the pure x86-64 encoder.
- `FLAGS=--wasm sh tests/run-groups.sh numbers` runs the same cases on WebAssembly (it needs the tools of `tests/wasm/`).

## Steps / inputs
| Test file | What it checks |
|---|---|
| `tests/cases/numbers/int_and_real_convert_both_ways.ridgun` | `int to real`, `real to int`, `real round`, `real floor` and `real ceil` give the values of FR-COMP-027. A `Real` of 1.0e30 and its negative give the greatest and the least `Int`. A conversion inside a longer expression gives the right `Int`. |
| `tests/cases/numbers/int_is_not_a_real_without_a_conversion.ridgun` | `real to int 3` stops the build. The message says the argument has type `Int` and `Real` is expected. |
| `tests/cases/numbers/a_real_literal_takes_an_exponent.ridgun` | AC-12: literals with an exponent after a point and after digits, with a sign or none; equal to `str to real` of the text; in a pattern, a list, a tensor fill, after a minus; `e1` stays a name and `0x1e03` hexadecimal. |
| `tests/cases/numbers/a_real_too_big_or_too_small_for_six_decimals_is_written_with_its_exponent.ridgun` | "A Real written in the program" point 3: `echo` and `{x}` of a value of 2^64 or more, or under 0.0000005, with its exponent; the other values as before; `Tensor[Real * n] with v` and `Tensor[Int * n] with v` written in place print with their element type. |
| `tests/cases/numbers/a_real_written_with_its_exponent_a_million_times_leaves_no_block.ridgun` | Memory: a million texts of Reals with their exponent and a million literals with an exponent leave no block. |

## Expected results (map to acceptance criteria)
- FR-COMP-027 AC-1 → `int_and_real_convert_both_ways.ridgun` (line `7.0 -3.0`).
- FR-COMP-027 AC-2 → `int_and_real_convert_both_ways.ridgun` (line `2 -2`).
- FR-COMP-027 AC-3 → `int_and_real_convert_both_ways.ridgun` (line `3 -3 2`).
- FR-COMP-027 AC-4 → `int_and_real_convert_both_ways.ridgun` (line `-3 3 4 -4`: the last two are whole numbers).
- FR-COMP-027 AC-5 → `int_and_real_convert_both_ways.ridgun` (the greatest and the least `Int`).
- FR-COMP-027 AC-6 → partly: `int_is_not_a_real_without_a_conversion.ridgun` proves an `Int` where a `Real` is asked. The reverse (a `Real` where an `Int` is asked) is not proven by an automated test of this TS.
- FR-COMP-027 AC-7 → the same two files, run on the three targets: the default run of the group uses the LLVM back end and the pure x86-64 encoder, and `FLAGS=--wasm` uses wasm32.
- FR-COMP-027 AC-8 → not proven by an automated test of this TS; `tests/cases/numbers/real_as_text_and_as_bits_is_exact.ridgun` (TS-COMP-011) proves it.
- FR-COMP-027 AC-9 → not proven by an automated test of this TS; `real_as_text_and_as_bits_is_exact.ridgun` (TS-COMP-011) proves it.
- FR-COMP-027 AC-10 → not proven by an automated test of this TS; the last two lines of `real_as_text_and_as_bits_is_exact.ridgun` (TS-COMP-011) prove it.
- FR-COMP-027 AC-11 → not proven by an automated test of this TS; `real_as_text_and_as_bits_is_exact.ridgun` and `tests/cases/numbers/real_to_bits_of_an_int_fails.ridgun` (both TS-COMP-011) prove it.

## Not covered here (to avoid duplication)
- see TS-COMP-011 for a `Real` as text and as its 64 bits (AC-8 to AC-11). Those two files carry the marker `@tests TS-COMP-011`, not this one.
- see TS-COMP-030 for the conversions of NaN and of the infinities (`real_special_values_follow_ieee.ridgun`).
- see TS-COMP-016 for `str to int` and 64-bit `Int` literals (FR-COMP-016).
- The Windows and macOS targets do not have these builtins (FR-COMP-027, "Scope").

## Tests without a marker that belong here
none
