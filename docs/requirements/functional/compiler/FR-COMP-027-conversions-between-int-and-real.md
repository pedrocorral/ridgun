---
id: FR-COMP-027
title: Conversions between Int and Real
status: implemented
priority: must
created: 2026-11-17
updated: 2026-12-13
depends_on:
  - FR-COMP-004
related:
  - ADR-0013
verified_by: [TS-COMP-011, TS-COMP-027]
---
# FR-COMP-027 — Conversions between `Int` and `Real`

## Statement
The language has no implicit conversion between `Int` and `Real`. A program converts with one of
five functions. They are built in: a program calls them without an import.

| Function | Type | Result |
|---|---|---|
| `int to real n` | `Int => Real` | the `Real` nearest to n (exact when \|n\| <= 2^53) |
| `real to int x` | `Real => Int` | x without its fraction (toward zero) |
| `real round x` | `Real => Int` | the integer nearest to x; a half goes away from zero |
| `real floor x` | `Real => Int` | the greatest integer not above x |
| `real ceil x` | `Real => Int` | the least integer not below x |

The four functions that give an `Int` are total:
- a value above the `Int` range gives the greatest `Int`;
- a value below it gives the least `Int`;
- a value that is not a number gives 0.

None of them stops the program.

### A `Real` as text and as its 64 bits
Four more functions. A program calls them without an import: `real to str` and `str to real` are
functions of the prelude (FR-COMP-024), `real to bits` and `real from bits` are built in.

| Function | Type | Result |
|---|---|---|
| `real to str x` | `Real => String` | the shortest decimal that reads back to the same `Real` |
| `str to real s` | `String => Real` | the `Real` nearest to the decimal of the text |
| `real to bits x` | `Real => Int` | the 64 bits of x (IEEE 754 binary64) as an `Int` |
| `real from bits n` | `Int => Real` | the `Real` with those 64 bits |

- `real to str` writes `0.1`, not `0.1000000000000000055`. For the two infinities and for
  the value that is not a number it writes `inf`, `-inf` and `nan`.
- `str to real` takes a tie to the even `Real`. It ignores the spaces around the number. It reads
  `inf`, `-inf` and `nan`.

`str to real` is total, as `str to int` is (FR-COMP-016 point 4): **a text that is not a number
gives 0.0**. A number is the whole of the text, and it is made of:
- a sign or none;
- digits with a point or without, one digit at least (`12`, `12.`, `.5`);
- an exponent or none (`e` or `E`, a sign or none, one digit at least).

`inf`, `-inf` and `nan` are numbers for this rule too.

So `abc`, an empty text, `-`, `.`, `1e`, `e5`, `--1` and `12abc` all give 0.0. A number too large
gives `inf`; one too small gives 0.0.

`real to str` and `str to real` are each other's inverse on every `Real` that is a number:
`str to real (real to str x) == x`.

## Rationale
- Without these functions a `Real` could be made from an `Int` only through text, and an `Int` from
  a `Real` not at all.
- The names follow `int to str` and `str to int`.
- The conversion is always written, so a reader sees where precision or a fraction is lost.
- The functions are total because a conversion that can stop a program needs a check before every
  call. Saturation is the choice of the IEEE-754 conversion of Rust and WebAssembly (`trunc_sat`).

### A `Real` written in the program, and its text in `echo`
1. **A literal takes an exponent.** A `Real` literal is one of two forms:
   - digits, a point and digits, and an exponent or none (`1.5`, `1.0e30`, `2.5E-7`, `1.5e+2`);
   - digits and an exponent (`1e9`).

   The exponent is `e` or `E`, a sign or none, and digits: the form `str to real` reads.
2. **A literal is the `Real` `str to real` gives for its text** when one rounding is enough. One
   rounding is enough for at most 15 significant digits (below 2^53) and an exponent from -22
   to 22, or up to 37 when the digits times the power above 10^22 stay below 2^53.
   - A literal outside those bounds has 17 digits, or an exponent below -22 with digits that do not
     divide exactly. The running program works it out with powers of ten made one by one, and it
     may be one step away. `str to real` of its text is the nearest.
   - Not chosen: the literal as its 64 bits, worked out by the compiler with `str to real`. The
     compiler carries a number written in a program in 63 bits, and a loop over the elements of
     tensors (FR-COMP-031) reads a `Real` literal by its text.
3. **`echo` and `{x}` of a `Real`** write the integer part, a point and up to six decimals (`0.3`
   for `0.1 + 0.2`; `real to str` gives every digit). A value of 2^64 or more, or under 0.0000005
   and not zero, has no such text. It is written with one digit before the point, up to six
   decimals and its exponent, `1.0e30`, `2.5e-7`, as `real to str` writes them.

## Acceptance Criteria
1. **AC-1**: `int to real 7` is `7.0`; `int to real (0 - 3)` is `-3.0`.
2. **AC-2**: `real to int 2.9` is 2 and `real to int (0.0 - 2.9)` is -2.
3. **AC-3**: `real round 2.5` is 3, `real round (0.0 - 2.5)` is -3, `real round 2.4` is 2.
4. **AC-4**: `real floor (0.0 - 2.1)` is -3 and `real ceil 2.1` is 3; a whole number is not changed
   by either.
5. **AC-5**: `real to int 1.0e30` is 9223372036854775807 and `real to int (0.0 - 1.0e30)` is
   -9223372036854775808.
6. **AC-6**: passing an `Int` where a `Real` is asked (or the reverse) is a type error.
7. **AC-7**: the results are the same for a program built the LLVM way, by the x86-64 encoder and
   for wasm32.
8. **AC-8**: `real to str 0.1` is `0.1`; `real to str (0.1 + 0.2)` is `0.30000000000000004`;
   `str to real (real to str x) == x` for a third, the largest and the smallest `Real`.
9. **AC-9**: `str to real` of a text of 36 digits, of a tie at 2^53 and of a number below 2^-1022
   gives the nearest `Real`, a tie to the even one.
10. **AC-10**: `str to real` gives 0.0 for `abc`, an empty text, `-`, `.`, `1e`, `e5`, `--1`,
    `12abc` and `1.5x`; and the number for `12.`, `1e0`, `.5`, `-3E-7`, `+5` and a number with
    spaces around it.
11. **AC-11**: `real to bits 1.0` is 4607182418800017408 and `real from bits` of it is 1.0;
    `real to bits` of an `Int` is a type error.
12. **AC-12**: `1.0e30`, `2.5E-7`, `1.5e+2`, `1e9`, `3E0`, `-1e-3` build and `echo` writes
    `1.0e30`, `2.5e-7`, `150.0`, `1000000000.0`, `3.0`, `-0.001`;
    `1.0e30 == str to real "1.0e30"`; a pattern `1.5e2`, a list and a tensor fill take an exponent;
    `e1` after a space is a name and `0x1e03` is hexadecimal.

## Scope
The five functions of the first table are in every program built for Linux x86-64 and for wasm32
(AC-7). A program built for Windows or macOS does not have them yet (TASK-0096).

## Rationale of the second group
- Vonkeep asked for the 64 bits of a `Real` and for its exact text in both directions
  (`/tmp/ridgunc-requests.md`, item 7, 2026-11-17): a database writes a `Real` to a page and to a
  text and must read the same value back.
- Why a text that is not a number gives 0.0 and not an error: the conversions of this requirement
  are total, and `str to int` already gives 0 for such a text. Two functions of one family with two
  rules would have to be learnt apart.
- Why the whole text must be the number: `str to int "12abc"` is 0, and `str to real` follows the
  same rule. A program that wants the number at the start of a longer text cuts the text first.
- Not decided here: whether a text that is not a number should be an error in both functions. That
  would change `str to int` too (FR-COMP-016) and every program that relies on 0.

## State
| Criterion | Cases |
|---|---|
| AC-1 to AC-7 | `tests/cases/numbers/` |
| AC-8, AC-9, AC-11 | `tests/cases/numbers/real_as_text_and_as_bits_is_exact.ridgun`, `real_to_bits_of_an_int_fails.ridgun` |
| AC-10 | the last two lines of `real_as_text_and_as_bits_is_exact.ridgun`, built the LLVM way, by the x86-64 encoder and for wasm32 |

## Deviations of the installed compiler
Checked on 1.1.68, 2026-12-13. The text above is the rule; these are the places where the
compiler does not follow it.
- Scope, "Windows and macOS do not have them": a build for macOS is refused for every program
  (it needs a code signature); a build for Windows writes a file, which was not run.

## History
- 1.0.75: `real to str`, `str to real`, `real to bits` and `real from bits` were added (AC-8,
  AC-9, AC-11), asked by Vonkeep. They had no requirement until 2026-11-25.
- 1.0.83 (2026-11-25): `str to real` gives 0.0 unless the whole text is a number (AC-10). Up to
  1.0.82 `str to real "12abc"` was 12.0: the reader stopped at the first character that was not
  part of a number and said nothing of the rest. It was found by reading the code
  (docs/compiler/FINDINGS.md, A40) and made the same as `str to int`.
- 1.1.2 (2026-12-05): a literal takes an exponent. Up to 1.1.1 `1.0e30` was `1.0` followed by a
  name `e30`.
- 1.1.2: `echo` writes a `Real` of 2^64 or more, or under 0.0000005 and not zero, with its
  exponent. Up to 1.1.1 it wrote `18446744073709551615.0` or `0.0`.
- 2026-12-13: restated as behaviour (ADR-0048). The text no longer names the file of the runtime
  and the numbers of its built-in functions; the versions left the headings and the State table.
