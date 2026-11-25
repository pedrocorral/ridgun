---
id: TS-COMP-019
title: Sparse tensors, their density tools and the conversion between sparse and dense (no test yet)
level: functional
covers: [FR-COMP-019]
status: planned
automated_in: []
---
# TS-COMP-019 — Sparse tensors, density tools and explicit conversion

FR-COMP-019 has the status `draft`. The compiler has no sparse tensor: the names `tensor stored`, `tensor density`, `sparse threshold`, `worth sparse`, `to dense` and `to sparse` are in no file of `src/` and in no test. This document says which tests are to be written when the requirement is implemented. No test file carries `@tests TS-COMP-019`.

## Preconditions / fixtures
- None today. The requirement leaves open the syntax of a sparse type, the formats, how a threshold is measured and the flag of the diagnostic build ("Open questions"). A test can be written only after these are decided.

## Steps / inputs
- No test file.

## Expected results (map to acceptance criteria)
- FR-COMP-019 AC-1 → not proven by an automated test of this TS. Needs a case: a sparse tensor of shape 100 × 100 with 50 stored values; `tensor size`, `tensor stored`, `tensor density`.
- FR-COMP-019 AC-2 → not proven by an automated test of this TS. Needs a case: `to dense (to sparse t)` equals `t`, and the count of stored values after `to sparse`.
- FR-COMP-019 AC-3 → not proven by an automated test of this TS. Needs a case: `worth sparse t op` against `tensor density t < sparse threshold op`.
- FR-COMP-019 AC-4 → not proven by an automated test of this TS. Needs a test that reads the output of the build (a warning with the name of the function, exit status 0); a case of `tests/cases/` checks the output of the program, so this is a script of `tests/runtime/`.
- FR-COMP-019 AC-5 → not proven by an automated test of this TS. Needs a script that builds one program twice (diagnostic and normal) and compares what each prints.

## Not covered here (to avoid duplication)
- see TS-COMP-018 and TS-COMP-020 for the dense `Tensor` of today.
- Automatic conversion and sparse tensors on the GPU are out of the scope of the requirement.
