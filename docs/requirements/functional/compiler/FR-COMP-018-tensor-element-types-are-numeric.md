---
id: FR-COMP-018
title: Tensor Element Types Are Numeric
type: functional
domain: compiler
status: implemented
priority: must
created: 2026-11-07
updated: 2026-12-25
depends_on:
  - FR-COMP-016
verified_by: [TS-COMP-018]
---
# FR-COMP-018 — Tensor Element Types Are Numeric

> Only `Tensor_GPU` keeps this rule. `Tensor` accepts any element type (`FR-COMP-020`).

## Statement
1. **Numeric element types.** A tensor of numbers stores one 64-bit number per element, except
   the packed types: `Tensor[U8]` and `Tensor[Byte]` store one byte per element (FR-COMP-022),
   `Tensor[U16]` two and `Tensor[U32]` four (FR-COMP-031 point 4). The numeric
   element types, written as `Tensor[T * n ...]` or `Tensor[T]` in a type or
   in an allocation expression, are `Int`, `Byte`, `U8`, `U16`, `U32`, `U64`, `I8`, `I16`, `I32`,
   `I64`, `Usize`, `Real` and `Float`. The element type of a `Tensor_GPU` is one of them.
2. **Compile error.** For `Tensor_GPU`, any other element type (for example `String`, `Bool`,
   `Char`, a list or a user-defined type) is a compile error:
   `syntax error: Tensor_GPU element type '<T>' is not supported: a Tensor_GPU holds numbers only
   (Int, Byte, U8, U16, U32, U64, I8, I16, I32, I64, Usize, Real, Float) in function '<name>'`.

## Rationale
Before 0.9.35 the compiler ignored the element type. `Tensor[String * 3]` compiled,
`t_(1) = "hola"` stored nothing and `t_(1)` gave `0`, without any error. `Tensor[Bool * n]` lost
`True` the same way. Found while reviewing the ridgun-libs request for an `Array A` type
(2026-11-07).

## Acceptance Criteria
1. **AC-1**: `Tensor_GPU[String * 3]` in an expression fails to build with the message of point 2
   (`tests/cases/tensors/tensor_gpu_of_string_fails.ridgun`).
2. **AC-2**: `Tensor_GPU[Bool * n]` in a parameter type fails to build, and the message names the
   function (`tests/cases/tensors/tensor_gpu_of_bool_in_signature_fails.ridgun`).
3. **AC-3**: `Int`, `U64`, `Byte` and `Real` tensors still build, and integer tensors keep the
   values written to them (`tests/cases/tensors/numeric_tensor_elements_still_build.ridgun`).

## Deviations of the installed compiler
Checked on 1.1.68, 2026-12-13. The text above is the rule; these are the places where the
compiler does not follow it.
- Point 2, a list as the element of a `Tensor_GPU`: `Tensor_GPU[[Int] * 2]` passes
  `ridgunc check`.
- `Tensor(T, n ...)` is no form of the language (FR-COMP-020 point 1, the owner, 2026-12-25).
  It does not build, in a signature or as an expression, but no message gives the form with
  brackets (FR-COMP-020 point 1, Deviation).

## History
- 0.9.35: this requirement, for `Tensor` and `Tensor_GPU`. Before, the element type was ignored.
- 0.9.37 (`FR-COMP-020`): `Tensor` accepts any element type, and only `Tensor_GPU` keeps the
  rule. Before 0.9.37 the compile error of point 2 also applied to `Tensor`.
- 2026-12-13 (ADR-0048): history moved here.
- 2026-12-13: point 1 named `U8` and `Byte` as the only packed types; FR-COMP-031 point 4 packs
  `U16` and `U32` too (checked on 1.1.68 with `tensor bytes`).
- 2026-12-25 (the owner's decision): point 1 named `Tensor(T, n ...)` as a third way to write the
  type. It is gone (FR-COMP-020 point 1 and History).
