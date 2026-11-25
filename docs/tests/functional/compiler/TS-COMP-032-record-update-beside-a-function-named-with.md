---
id: TS-COMP-032
title: A record update with `with` is read as a record update also when a function has a name that starts with `with`
level: functional
covers: [FR-COMP-032]
status: automated
automated_in:
  - tests/cases/records/record_update_beside_a_function_named_with.ridgun
---
# TS-COMP-032 — A record update beside a function named `with ...`

## Preconditions / fixtures
- The compiler under test: `bin/ridgunc` (or `RIDGUNC=<path>`).
- Run the case with `sh tests/run-groups.sh records`. It is built and run with the LLVM back end and with the pure x86-64 encoder. `FLAGS=--wasm` runs it on WebAssembly.
- The case is one file with one module. It needs no library.

## Steps / inputs
| Test file | What it checks |
|---|---|
| `tests/cases/records/record_update_beside_a_function_named_with.ridgun` | The program declares a record `St` with a field `entries` and a function `with entries`. `st with entries = x` changes the field, in the body of that function and elsewhere. `with entries t xs` still calls the function. A call of the function followed by `with count = 0` updates the result of the call. |

## Expected results (map to acceptance criteria)
The source line of the test names no requirement (it names a report of the libs team of 2026-11-19; the fix is commit `c083316`, 1.0.46). FR-COMP-032 is the requirement that says how words are read as names (points 8 and 9), so it is the nearest one. The test proves none of its acceptance criteria.
- FR-COMP-032 AC-1 → not proven by an automated test of this TS; `tests/runtime/run-modules.sh` (no marker) builds one project for it.
- FR-COMP-032 AC-2 → not proven by an automated test of this TS; `tests/runtime/run-modules.sh`.
- FR-COMP-032 AC-3 → not proven by an automated test of this TS; `tests/runtime/run-modules.sh`.
- FR-COMP-032 AC-4 → not proven by an automated test of this TS; `tests/runtime/run-modules.sh`.
- FR-COMP-032 AC-5 → not proven by an automated test of this TS; `tests/runtime/run-modules.sh`.
- FR-COMP-032 AC-6 → not proven by an automated test of this TS; `tests/runtime/run-modules.sh`.
- FR-COMP-032 AC-7 → not proven by an automated test of this TS; `tests/runtime/run-modules.sh`.
- FR-COMP-032 AC-8 → not proven by an automated test of this TS; `tests/runtime/run-modules.sh`.
- FR-COMP-032 AC-9 → not proven by an automated test of this TS; `tests/runtime/run-modules.sh`.
- beyond the criteria → `record_update_beside_a_function_named_with.ridgun` proves a limit of point 9 of FR-COMP-032 ("words that together name a function in scope are that name"): `with`, one word and `=` in the middle of a line are the record form, also when the words `with entries` name a function in scope. No requirement states this rule. It needs a point and a criterion in a requirement (FR-COMP-032, or the requirement of record updates), or the marker of the test must change.

## Not covered here (to avoid duplication)
- What a module sees of other modules (FR-COMP-032 AC-1 to AC-9) is proven by `tests/runtime/run-modules.sh`, which carries no marker.
- see TS-COMP-005 for `not`, `with` and the operator words as words of a function name (`tests/cases/names/not_and_with_in_function_names.ridgun`).
- see TS-COMP-025 for `with` on an opaque record from another module.
- The plain record update `r with f = v, g = w` is checked by `tests/cases/records/with_update.ridgun`, which carries no marker and names no requirement.

## Tests without a marker that belong here
- `tests/runtime/run-modules.sh` → FR-COMP-032 AC-1 to AC-9 (its header names FR-COMP-032). The projects of the script are not mapped one by one to the criteria in this document. The script also holds later cases that belong to other requirements (bundles, `arch ::` variants, functions held in variables).
