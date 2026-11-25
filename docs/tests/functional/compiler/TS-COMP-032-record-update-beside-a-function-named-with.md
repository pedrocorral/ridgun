---
id: TS-COMP-032
title: A record update with `with` is read as a record update also when a function has a name that starts with `with`
level: functional
covers: [FR-COMP-032]
status: automated
automated_in:
  - tests/cases/records/record_update_beside_a_function_named_with.ridgun
  - tests/runtime/run-modules.sh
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
The source line of the test names no requirement (it names a report of the libs team of 2026-11-19; the fix is commit `c083316`, 1.0.46). FR-COMP-032 is the requirement that says how words are read as names (points 8 and 9), so it is the nearest one. That case proves none of its acceptance criteria; the script `tests/runtime/run-modules.sh` proves them.
- FR-COMP-032 AC-1 → `tests/runtime/run-modules.sh`, project `import_does_not_bring_what_the_module_imports`: the build stops with `'inner_value' is in a module this one does not import`.
- FR-COMP-032 AC-2 → `tests/runtime/run-modules.sh`, project `export_offers_an_imported_module`: prints `42`.
- FR-COMP-032 AC-3 → `tests/runtime/run-modules.sh`, project `export_of_a_module_in_a_folder`: prints `42`.
- FR-COMP-032 AC-4 → `tests/runtime/run-modules.sh`, project `one_name_in_two_imported_modules_must_say_the_module`: the build stops with `is in more than one of the modules this one uses`; the rest of the message ("write the module first") is not checked.
- FR-COMP-032 AC-5 → `tests/runtime/run-modules.sh`, project `two_files_of_one_name_in_two_folders_are_two_modules`: prints `k`.
- FR-COMP-032 AC-6 → `tests/runtime/run-modules.sh`, project `function_wins_over_a_field_of_a_module_not_imported`: prints `word task`.
- FR-COMP-032 AC-7 → `tests/runtime/run-modules.sh`, project `two_words_are_not_a_field_with_an_underscore`: prints `3 1`.
- FR-COMP-032 AC-8 → `tests/runtime/run-modules.sh`, project `words_of_a_name_among_arguments_stay_one_name`: prints `7 7 mine`.
- FR-COMP-032 AC-9 → `tests/runtime/run-modules.sh`, project `bundle_with_a_prelude_name_leaves_the_prelude_whole`: prints `30`.
- beyond the criteria → `record_update_beside_a_function_named_with.ridgun` proves a limit of point 9 of FR-COMP-032 ("words that together name a function in scope are that name"): `with`, one word and `=` in the middle of a line are the record form, also when the words `with entries` name a function in scope. No requirement states this rule. It needs a point and a criterion in a requirement (FR-COMP-032, or the requirement of record updates), or the marker of the test must change.

## Not covered here (to avoid duplication)
- The later projects of `tests/runtime/run-modules.sh` (bundles with `arch ::` and `idem ::` functions, functions held in variables, names that two modules declare) belong to other requirements: see TS-COMP-034, TS-COMP-012 and TS-COMP-028, whose markers the script also carries.
- see TS-COMP-005 for `not`, `with` and the operator words as words of a function name (`tests/cases/names/not_and_with_in_function_names.ridgun`).
- see TS-COMP-025 for `with` on an opaque record from another module.
- The plain record update `r with f = v, g = w` is checked by `tests/cases/records/with_update.ridgun`, which carries no marker and names no requirement.

## Tests that got the marker on 2026-11-25
These files proved a criterion of this TS, or a point of its requirement, and carried no marker. They carry `@tests TS-COMP-032` now and are in `automated_in`. What each one proves, as it was written when the list was made:

- `tests/runtime/run-modules.sh` → FR-COMP-032 AC-1 to AC-9 (its header names FR-COMP-032), one project for each criterion, as the list above says. The script also holds later projects that belong to other requirements (bundles, `arch ::` variants, functions held in variables).
