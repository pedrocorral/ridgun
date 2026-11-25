---
id: TS-COMP-018
title: A `Tensor_GPU` holds numbers only; tensors of numeric element types build and keep their values
level: functional
covers: [FR-COMP-018]
status: automated
automated_in:
  - tests/cases/tensors/numeric_tensor_elements_still_build.ridgun
  - tests/cases/tensors/tensor_gpu_of_bool_in_signature_fails.ridgun
  - tests/cases/tensors/tensor_gpu_of_string_fails.ridgun
---
# TS-COMP-018 — Numeric element types of tensors and of `Tensor_GPU`

## Preconditions / fixtures
- The compiler `bin/ridgunc` (or the one named by `RIDGUNC`).
- The LLVM tools for the LLVM path. The runner builds each case for LLVM and for the pure x86-64 encoder.
- No GPU is needed: the two `Tensor_GPU` cases stop at build time.
- Run: `sh tests/run-groups.sh tensors`. For WebAssembly: `FLAGS=--wasm sh tests/run-groups.sh tensors`.

## Steps / inputs
| Test file | What it checks |
|---|---|
| `tests/cases/tensors/tensor_gpu_of_string_fails.ridgun` | A `Tensor_GPU` of `String` in an expression stops the build with `Tensor_GPU element type 'String' is not supported: a Tensor_GPU holds numbers only`. |
| `tests/cases/tensors/tensor_gpu_of_bool_in_signature_fails.ridgun` | A `Tensor_GPU` of `Bool` in a parameter type stops the build. The message lists the numeric types and names the function (`in function 'count set'`). |
| `tests/cases/tensors/numeric_tensor_elements_still_build.ridgun` | Tensors of `Int`, `U64`, `Byte` and `Real` build. Integer tensors keep the values written to them. |

## Expected results (map to acceptance criteria)
- FR-COMP-018 AC-1 → `tensor_gpu_of_string_fails.ridgun`
- FR-COMP-018 AC-2 → `tensor_gpu_of_bool_in_signature_fails.ridgun`
- FR-COMP-018 AC-3 → `numeric_tensor_elements_still_build.ridgun`
- beyond the criteria → the two `Tensor_GPU` cases also prove the second sentence of FR-COMP-020 §7 (`Tensor_GPU` keeps numeric elements only). TS-COMP-020 points here for it.

## Not covered here (to avoid duplication)
- `Tensor` with non-numeric elements (`String`, `Bool`, lists, tuples, ADTs): see TS-COMP-020.
- `Tensor[U8]` and `Tensor[Byte]` stored one byte per element: see TS-COMP-022.
- The other numeric element types of Statement §1 (`U16`, `U32`, `I8`, `I16`, `I32`, `I64`, `Usize`, `Float`): no test of this TS allocates them.
- Sparse tensors (FR-COMP-019): no TS exists for them.

## Tests without a marker that belong here
none
