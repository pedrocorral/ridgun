---
id: TS-COMP-033
title: "`siphash13 range` and `siphash13 range low` give SipHash-1-3 of a range of bytes, and 0 for a bad key or range"
level: functional
covers: [FR-COMP-033]
status: automated
automated_in:
  - tests/cases/strings/siphash13_range_matches_the_reference.ridgun
---
# TS-COMP-033 — `siphash13 range`

## Preconditions / fixtures
- The compiler under test: `bin/ridgunc` (or `RIDGUNC=<path>`).
- Run the case with `sh tests/run-groups.sh strings`. It is built and run with the LLVM back end and with the pure x86-64 encoder.
- `FLAGS=--wasm sh tests/run-groups.sh strings` runs it on WebAssembly.
- The reference values are the vectors of the libs suite `test hash`: key `00 01 .. 0f`, input `00 01 .. n-1`.

## Steps / inputs
| Test file | What it checks |
|---|---|
| `tests/cases/strings/siphash13_range_matches_the_reference.ridgun` | The hash of the input of n bytes for n = 0, 1, 7, 8, 15, 16, 25, 64. A range in the middle of a longer text. A key and data given as `Tensor[U8]`. `siphash13 range low` for n = 25. A key of 5 bytes. A range with `to` past the data and one with `from > to`. |

## Expected results (map to acceptance criteria)
- FR-COMP-033 AC-1 → `siphash13_range_matches_the_reference.ridgun` (the eight lines `n value`).
- FR-COMP-033 AC-2 → `siphash13_range_matches_the_reference.ridgun` (the lines `middle` and `tensor`).
- FR-COMP-033 AC-3 → `siphash13_range_matches_the_reference.ridgun` (the line `low 705b0979`).
- FR-COMP-033 AC-4 → `siphash13_range_matches_the_reference.ridgun` (the lines `bad key 0` and `bad range 0 0`).
- FR-COMP-033 AC-5 → the same file, run with `FLAGS=--wasm`.

## Not covered here (to avoid duplication)
- see TS-COMP-022 for the other functions on the bytes of a `Tensor[U8]` (`crc32 range`, conversions, files).
- see TS-COMP-034 for SHA-256 written with processor operations.
- The speed of the builtin (the reason of the requirement) has no criterion and no test.

## Tests without a marker that belong here
none
