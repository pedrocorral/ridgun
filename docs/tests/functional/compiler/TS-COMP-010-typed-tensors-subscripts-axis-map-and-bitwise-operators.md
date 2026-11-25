---
id: TS-COMP-010
title: Typed tensors with shape patterns, subscript reads, writes and views, map along an axis, and the bitwise operators on 64-bit integers
level: functional
covers: [FR-COMP-010]
status: automated
automated_in:
  - src/test/ridgun/test llvm codegen.ridgun
  - src/test/ridgun/test parallel and tensors.ridgun
  - tests/cases/tensors/elementwise_operators_match_the_scalar_ones.ridgun
---
# TS-COMP-010 — Typed tensors, subscripts, `map … in` and bitwise operators

## Preconditions / fixtures
- The compiler `bin/ridgunc` (or the one named by `RIDGUNC`) and the LLVM tools.
- The two unit suites are programs of `src/test/ridgun/`; `bin/stable test` builds and runs them from the repository root. `test llvm codegen.ridgun` imports the module `llvm` of the compiler and runs `llc` on the IR it makes.
- Run the case with `sh tests/run-groups.sh tensors` (LLVM and the pure x86-64 encoder).
- Two checks of `test parallel and tensors.ridgun` are bounds of time on the machine of the run (500 ms, 200 ms).

## Steps / inputs
| Test file | What it checks |
|---|---|
| `src/test/ridgun/test parallel and tensors.ridgun` | Section "FR-COMP-010". Operators on Ints: `1 shl 8`, `256 shr 4`, `rotl`, `rotr`, `xor`, `and`, `or`, `not (not 42)`. Shape patterns: `(Tensor[Int * f * c] m)` and `(Tensor[Int * n] v)` bind the dimensions of a matrix and a vector; the same for `Tensor[Byte]`. `Tensor[Byte * 2 * 3]`, `Tensor[Int * 2 * 3]`, `Tensor[U64 * 8 * 16]` are made. `z_(1, 2) = 99` then a read; a column `m_(,1)` read; a row write `w_(0,) = …` and a column write `w_(,2) = …`; `map f m_(i,)` gives a changed copy and leaves `m`; `map f in m_ij` changes every element in place; `map f in z_(i,)` changes every row in place. `compress block` on two `Tensor[U64 * 8 * 16]`: `x_ij xor y_ij`, `\|\|map blamka p16 in z_(i,)`, `\|\|map blamka p8 in z_(,j)`; the result keeps the shape and its first element is not 0. 2 000 rounds of `blamka p16` leave no live block and take less than 500 ms. |
| `src/test/ridgun/test llvm codegen.ridgun` | `test tensor primitives`: a `Tensor[Int * 2 * 4]` keeps values with bit 62 and bit 63 set; `xor` twice and `rotr 24` then `rotl 24` give the 64-bit value back; a row copy `m_(1,) = m_(0,)` and a column `m_(,1)` keep 64-bit elements; a function that writes `m_(1, 2)` changes the tensor of its caller. `test llvm instr emission`: the IR calls the row and column routines for the builtins 92 to 95. |
| `tests/cases/tensors/elementwise_operators_match_the_scalar_ones.ridgun` | `a_ij shl b_ij`, `shr`, `rotl`, `rotr` on two `Tensor[U64 * 5]` give the value of the operator on each pair of elements. |

## Expected results (map to acceptance criteria)
- FR-COMP-010 AC-1 → partly: `test parallel and tensors.ridgun` proves `Tensor[Byte]` and `Tensor[Int]` in a signature, `Tensor[U64 * 16]`, `Tensor[U64 * 8 * 16]`, `Tensor[U64 * _]` and patterns that bind dimensions, in `fn ::`. `Tensor[Byte^4]` (a rank without sizes), a tensor pattern in an `op ::`, and "format" (the formatter on these types) are not proven.
- FR-COMP-010 AC-2 → partly: `test parallel and tensors.ridgun` (the eight operators on Ints), `test llvm codegen.ridgun` (`xor`, `rotr`, `rotl`, `shr`, `and`, `or` on full 64-bit values), `elementwise_operators_match_the_scalar_ones.ridgun` (`shl`, `shr`, `rotl`, `rotr` element by element). `x_ij xor y_ij` runs inside `compress block`, where only "not 0" is checked; element-wise `and` and `or` have no test here. "1-cycle native instructions" is not proven: no test reads the machine code.
- FR-COMP-010 AC-3 → partly: `test parallel and tensors.ridgun` proves a write by subscript in place, a column view, row and column writes, `map f in m_(i,)` and `||map f in m_(i,)` / `||map f in m_(,j)`. The BlaMka test builds and runs, but its result is not compared with a reference block: only the shape and "first element not 0". `map f in m_(,j)` without `||`, a range `m_(r1..r2, c1..c2)` and `m_(i=a..b,)` are not proven. "No heap copy for a view" is not measured.
- beyond the criteria → `test llvm codegen.ridgun` proves the last line of point 1 of the Statement (64-bit elements are kept without a pass through `f64`).

## Not covered here (to avoid duplication)
- see TS-COMP-022 for `Tensor[U8]`, TS-COMP-020 for tensors of other element types and bounds errors, TS-COMP-018 for the element types.
- see TS-COMP-030 and TS-COMP-031 for element-wise expressions, packed `U16` / `U32` tensors and the fused loop.
- see TS-COMP-011 for the sections "FR-COMP-011" of the two suites (allocation time, in-place change of an argument). Both suites carry `@implements FR-COMP-011`, not a marker of TS-COMP-011.
