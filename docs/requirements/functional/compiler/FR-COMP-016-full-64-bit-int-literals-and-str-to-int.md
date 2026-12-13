---
id: FR-COMP-016
title: Full 64-Bit Int Literals and str to int (RG-113)
type: functional
domain: compiler
status: implemented
priority: must
created: 2026-11-07
updated: 2026-12-13
depends_on:
  - FR-COMP-004
  - FR-COMP-011
verified_by: [TS-COMP-016]
---
# FR-COMP-016 — Full 64-Bit `Int` Literals and `str to int` (RG-113)

Until 2026-12-13 the notes of this text named internal parts of the compiler. They now say what
is done, not which part does it (ADR-0048).

## Statement
`Int` is a 64-bit signed integer (`tutorials.md`: "`Int` - 64-bit integers"). Every way of writing
or reading an `Int` gives all 64 bits, on every back end (LLVM, the pure x86-64 and ARM64
encoders, Mach-O 64 and PE32+):

1. **Decimal literals.** A decimal literal in `0 .. 9223372036854775807` has exactly its written
   value. Digit separators (`_`) and the unit suffixes (`_KB`, `_MB`, `_GB`, `_ms`, `_s`, `_min`)
   keep their meaning.
2. **Range errors.** A decimal literal above `9223372036854775807`, also after a unit suffix is
   applied, is a compile error:
   `syntax error: integer literal '<text>' is out of range for Int
   (-9223372036854775808 .. 9223372036854775807) in function '<name>'`.
   The literal `9223372036854775808` is valid only directly after a unary minus, where it is the
   `Int` minimum; after a binary minus it is the same error.
3. **Hexadecimal literals.** A hexadecimal literal (`0x` / `0X`) is the 64-bit two's-complement
   bit pattern of its digits, so `0x8000000000000000` is `-9223372036854775808` and
   `0xFFFFFFFFFFFFFFFF` is `-1`. More than 16 significant hex digits are a compile error with the
   message of point 2.
4. **`str to int`.** `str to int s` gives the exact 64-bit value of `s` and keeps its rules of
   reading:
   - leading and trailing ASCII whitespace (bytes 9-13 and 32) is ignored;
   - `_` is ignored anywhere;
   - an optional `+` or `-` sign is accepted;
   - a `0x` / `0X` prefix selects base 16 (its sign follows the prefix);
   - the result is `0` for a text that is not a number or does not fit in `Int`.
5. **Literal patterns.** An `Int` literal pattern (`f 9223372036854775807 = ...`,
   `f -9223372036854775808 = ...`) matches exactly the value it denotes.

## Implementation notes
- The digits of a literal are added up with 64-bit arithmetic as the file is read; the literal
  does not pass through `str to int`. A literal out of range, and the magnitude of the `Int`
  minimum without its unary minus, are known at that moment and become the syntax errors of
  point 2.
- An immediate `Int` is tagged as `(n * 2) + 1` and holds only `-2^62 .. 2^62 - 1`. A wider
  literal is built as `(n / 2) * 2 + (n - (n / 2) * 2)`, an operation of two operands whose
  result is held in a block of the heap (FR-COMP-011 OPT-008), on every back end.
- A call of `str to int` goes to a helper that the compiler provides. A text of at most 17
  characters (always `|n| < 2^62`) is still read by the built-in of the runtime; a longer text is
  read with 64-bit arithmetic.

## Rationale
Before 0.9.34 the literal `9223372036854775807` compiled to `-1`, and `str to int` gave wrong
values for texts of 19 digits, without any error (Solstice register RG-113). Programs worked
around it: they computed the maximum and wrote their own readers of numbers.

## Acceptance Criteria
1. **AC-1**: `echo (int to str 9223372036854775807)`, `(-9223372036854775808)` and
   `4611686018427387904` print exactly those values, and literal patterns with those values match
   (`tests/cases/literals/rg113_int64_literals.ridgun`).
2. **AC-2**: `9223372036854775808`, `0 - 9223372036854775808`, a 17-digit hex literal and
   `9000000000_GB` fail to build with `integer literal '<text>' is out of range for Int`
   (`tests/cases/literals/rg113_*_fails.ridgun`,
   `rg113_int_min_magnitude_needs_unary_minus.ridgun`).
3. **AC-3**: `str to int` gives `9223372036854775807`, `-9223372036854775808` and every 19-digit
   value exactly, gives `0` for `9223372036854775808` and for invalid text, and gives the same
   results through `map str to int` (`tests/cases/strings/rg113_str_to_int_64bit.ridgun`).

## Deviations of the installed compiler
Checked on 1.1.68, 2026-12-13. The text above is the rule; these are the places where the
compiler does not follow it.
- Point 2, the message: it is printed as `syntax error at FILE:LINE:COLUMN: integer literal …`;
  after a binary minus it ends "(in the function 'main')"; for
  `echo 9223372036854775808` the error is printed twice.

## History
- 2026-12-13: the function was named `str_to_int` here; a built-in is written with spaces
  (FR-COMP-005 point 5), and `str_to_int` does not build.
- 0.9.34 (Solstice register RG-113): this requirement. Before, a literal above `2^62` and a text
  of 19 digits gave a wrong value without an error.
- 2026-12-13 (ADR-0048): restated as behaviour. The names of the internal tokens, of the internal
  operation and of the helper left the implementation notes.
