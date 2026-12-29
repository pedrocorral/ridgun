---
id: TS-COMP-030
title: Real follows IEEE 754 on its special values; element-wise operators on tensors give the value of the scalar operator
level: functional
covers: [FR-COMP-030]
status: automated
automated_in:
  - src/test/ridgun/test operator matrix.ridgun
  - tests/cases/numbers/comparison_of_lists_names_what_can_be_compared.ridgun
  - tests/cases/numbers/real_special_values_follow_ieee.ridgun
  - tests/cases/tensors/elementwise_operators_match_the_scalar_ones.ridgun
  - tests/cases/reals/a_function_of_any_type_finds_a_value_with_no_number_inside_equal_to_nothing.ridgun
  - tests/cases/tensors/an_operator_between_elements_and_a_whole_tensor_is_refused.ridgun
  - tests/cases/tensors/an_operator_on_a_product_with_no_name_is_refused.ridgun
---
# TS-COMP-030 — `Real` special values and element-wise operators

## Preconditions / fixtures
- The compiler under test: `bin/ridgunc` (or `RIDGUNC=<path>`).
- Run the cases with `sh tests/run-groups.sh numbers tensors`. Each case is built and run with the LLVM back end and with the pure x86-64 encoder.
- `FLAGS=--wasm sh tests/run-groups.sh numbers tensors` runs the same cases on WebAssembly.

## Steps / inputs
| Test file | What it checks |
|---|---|
| `tests/cases/numbers/real_special_values_follow_ieee.ridgun` | The six comparisons of NaN, `inf`, `-inf`, `0.0` and `-0.0` with each other. `x != x` as the test for NaN. `inf + 1`, `inf * 0`, `1/0`, `0/0`. `real to int`, `real round` and `real floor` of NaN and of the infinities. The text of `inf`, `-inf`, NaN and `-0.0`. |
| `tests/cases/tensors/elementwise_operators_match_the_scalar_ones.ridgun` | `shl`, `shr`, `rotl`, `rotr`, `/` and `%` on two `U64` tensors of 5 elements, and `+ - * /` on two `Real` tensors of 2 elements, give the value of the scalar operator on each element. |
| `src/test/ridgun/test operator matrix.ridgun` | Unit suite (run by `bin/stable test`). Each row of its table is an operator and two operand kinds (rows `S`: values in `main`; rows `E`: `a_ij op b_ij` on two tensors), with `ok` and the output or `err`. The suite writes a program for the row and builds it with the LLVM back end and with `--target x86_64-linux-pure`: an `err` row must stop the build with an error, an `ok` row must build, run with status 0 and print exactly the output. One row that does not hold ends the suite with status 1. |
| `tests/cases/numbers/comparison_of_lists_names_what_can_be_compared.ridgun` | `<` on two lists does not build, and the message is `comparison operator requires two Int, two Real, or two texts (Char or String), got [Int] and [Int]`. |
| `tests/cases/reals/a_function_of_any_type_finds_a_value_with_no_number_inside_equal_to_nothing.ridgun` | `==` and `!=` written in a function of any type: a pair, a list, a tensor and a record that hold a real that is no number are equal to nothing, the same value too, by name, handed on inside another value, through a function value and in `list contains`; values with no real are equal to themselves. |

## Expected results (map to acceptance criteria)
- FR-COMP-030 AC-1 → `real_special_values_follow_ieee.ridgun` (the lines `nan vs 0.0`, `nan vs nan`, `0.0 vs nan`, `nan vs inf`: each `FTFFFF`).
- FR-COMP-030 AC-2 → `real_special_values_follow_ieee.ridgun` (the lines `inf vs inf`, `inf vs -inf`, `0.0 vs -0.0`, and the line of `1/0`, `0/0` and `inf * 0`).
- FR-COMP-030 AC-3 → partly: `real_special_values_follow_ieee.ridgun` proves the text `inf -inf nan -0.0` and `real to int` of NaN, `inf` and `-inf`. `real to int` of `-0.0` is not printed by the case.
- FR-COMP-030 AC-4 → `elementwise_operators_match_the_scalar_ones.ridgun` (the lines `shl`, `shr`, `div`, `rem`).
- FR-COMP-030 AC-5 → `elementwise_operators_match_the_scalar_ones.ridgun` (the line `real`).
- FR-COMP-030 AC-6 → `test operator matrix.ridgun`: the suite is the table of the criterion and checks every row with the two back ends.
- FR-COMP-030 AC-7 → `real_special_values_follow_ieee.ridgun` and `elementwise_operators_match_the_scalar_ones.ridgun`, run with `FLAGS=--wasm`. The table of `test operator matrix.ridgun` is not run on WebAssembly.
- beyond the criteria → `elementwise_operators_match_the_scalar_ones.ridgun` also proves `rotl` and `rotr` between two `U64` tensors. `real_special_values_follow_ieee.ridgun` also proves `-inf < 1.0`, `inf + 1 == inf`, and `real round` and `real floor` of NaN and `-inf`.
- beyond the criteria → `comparison_of_lists_names_what_can_be_compared.ridgun` proves "the compiler says why" (point 1) for a pair of kinds the Statement does not list, two lists: the table of AC-6 has the row (`List < List` is `err`), and the case holds the text of the message (`docs/compiler/FINDINGS.md` D3). No requirement states that text.

Proven partly (points of the Statement that have no acceptance criterion of their own):
- The build errors of points 3, 4 and 5 (`shl` with a `Real` operand, `%` on a `Real` tensor, an operator between two tensors without subscripts): the table of `test operator matrix.ridgun` has the rows that do not build and checks that the build stops with an error. It does not check the text of the messages of points 3 and 5.

## Not covered here (to avoid duplication)
- see TS-COMP-027 for the five conversions on ordinary values.
- see TS-COMP-031 for element-wise expressions of any depth, packed element types, selection by index and the other operators (`mulhi`, `clmul`).
- see TS-COMP-011 for the text of a finite `Real` and its 64 bits (out of the scope of FR-COMP-030).
- Operators between a scalar and a whole tensor are out of the scope of FR-COMP-030.

## Tests that got the marker on 2026-11-25
These files proved a criterion of this TS, or a point of its requirement, and carried no marker. They carry `@tests TS-COMP-030` now and are in `automated_in`. What each one proves, as it was written when the list was made:

- `src/test/ridgun/test operator matrix.ridgun` → FR-COMP-030 AC-6 (every row of the table, with the LLVM back end and the pure x86-64 encoder). It is a unit-level suite; the other files of this TS are functional cases. It also carried `@tests FR-COMP-030`; that line was removed.
- `tests/cases/numbers/comparison_of_lists_names_what_can_be_compared.ridgun` → beyond the criteria (point 1 of the Statement, for two lists). Its `source:` line names `docs/compiler/FINDINGS.md` D3 and no requirement.
