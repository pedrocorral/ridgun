---
id: TS-COMP-030
title: Real follows IEEE 754 on its special values; element-wise operators on tensors give the value of the scalar operator
level: functional
covers: [FR-COMP-030]
status: automated
automated_in:
  - tests/cases/numbers/real_special_values_follow_ieee.ridgun
  - tests/cases/tensors/elementwise_operators_match_the_scalar_ones.ridgun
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

## Expected results (map to acceptance criteria)
- FR-COMP-030 AC-1 → `real_special_values_follow_ieee.ridgun` (the lines `nan vs 0.0`, `nan vs nan`, `0.0 vs nan`, `nan vs inf`: each `FTFFFF`).
- FR-COMP-030 AC-2 → `real_special_values_follow_ieee.ridgun` (the lines `inf vs inf`, `inf vs -inf`, `0.0 vs -0.0`, and the line of `1/0`, `0/0` and `inf * 0`).
- FR-COMP-030 AC-3 → partly: `real_special_values_follow_ieee.ridgun` proves the text `inf -inf nan -0.0` and `real to int` of NaN, `inf` and `-inf`. `real to int` of `-0.0` is not printed by the case.
- FR-COMP-030 AC-4 → `elementwise_operators_match_the_scalar_ones.ridgun` (the lines `shl`, `shr`, `div`, `rem`).
- FR-COMP-030 AC-5 → `elementwise_operators_match_the_scalar_ones.ridgun` (the line `real`).
- FR-COMP-030 AC-6 → not proven by an automated test of this TS; `src/test/ridgun/test operator matrix.ridgun` is the table of the criterion and carries no marker.
- FR-COMP-030 AC-7 → the same two files, run with `FLAGS=--wasm`.
- beyond the criteria → `elementwise_operators_match_the_scalar_ones.ridgun` also proves `rotl` and `rotr` between two `U64` tensors. `real_special_values_follow_ieee.ridgun` also proves `-inf < 1.0`, `inf + 1 == inf`, and `real round` and `real floor` of NaN and `-inf`.

Not proven by an automated test of this TS (points of the Statement that have no acceptance criterion of their own):
- The build errors of points 3, 4 and 5 (`shl` with a `Real` operand, `%` on a `Real` tensor, an operator between two tensors without subscripts). The table of AC-6 holds the rows that do not build.

## Not covered here (to avoid duplication)
- see TS-COMP-027 for the five conversions on ordinary values.
- see TS-COMP-031 for element-wise expressions of any depth, packed element types, selection by index and the other operators (`mulhi`, `clmul`).
- see TS-COMP-011 for the text of a finite `Real` and its 64 bits (out of the scope of FR-COMP-030).
- Operators between a scalar and a whole tensor are out of the scope of FR-COMP-030.

## Tests without a marker that belong here
- `src/test/ridgun/test operator matrix.ridgun` → FR-COMP-030 AC-6 (every row of the table, with the LLVM back end and the pure x86-64 encoder). It is a unit-level suite; the other two files of this TS are functional cases.
