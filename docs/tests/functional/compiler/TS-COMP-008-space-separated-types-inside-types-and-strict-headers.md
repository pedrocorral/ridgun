---
id: TS-COMP-008
title: Space-separated types are read the same way inside a type declaration, with generic types, and in a strict header
level: functional
covers: [FR-COMP-008]
status: automated
automated_in:
  - tests/cases/names/a_pipe_gives_its_value_to_the_function_a_local_begins.ridgun
  - tests/cases/names/a_line_names_its_value_by_the_first_word_of_a_function_in_every_form.ridgun
  - tests/cases/names/a_word_with_an_operand_beside_it_takes_the_value_of_a_pipe.ridgun
  - tests/cases/adts/function_type_in_a_type_gives_a_pair.ridgun
  - tests/cases/parallel/dag_values.ridgun
  - tests/cases/records/generic_record_with_parameters_inside_other_types.ridgun
  - tests/cases/strict/an_output_that_is_a_type_with_arguments_is_written_without_parentheses.ridgun
  - tests/cases/strict/header_error_after_many_functions_is_reported.ridgun
  - tests/cases/strict/headers_of_every_form_pass_strict_mode.ridgun
  - tests/cases/strict/output_with_a_generic_type_in_parentheses.ridgun
  - tests/cases/strict/the_output_alone_in_parentheses_is_said_as_written_in_parentheses.ridgun
  - tests/cases/strict/tuple_return_fails.ridgun
  - src/test/ridgun/test strict.ridgun
  - tests/runtime/run-strict.sh
---
# TS-COMP-008 — Space-separated types inside types and in strict headers

## Preconditions / fixtures
- The compiler `bin/ridgunc` is built (or `RIDGUNC` names another build).
- The LLVM tools (`opt`, `llc`) and `ld` are installed. The runner builds each case for LLVM and for the pure x86-64 encoder (`--target x86_64-elf`).
- Run the groups: `sh tests/run-groups.sh adts records strict`.
- Run the same cases for WebAssembly: `FLAGS=--wasm sh tests/run-groups.sh adts records strict`.
- Every build of these three cases uses `--strict`.

## Steps / inputs
| Test file | What it checks |
|---|---|
| `tests/cases/adts/function_type_in_a_type_gives_a_pair.ridgun` | Inside a `type`, the function type `(S J => S R)` has two parameters and a pair as result, as in a signature. `(S J => (S, R))` is the same type: the two programs print the same pair. |
| `tests/cases/records/generic_record_with_parameters_inside_other_types.ridgun` | The parameters of `type W S J R = ...` count where they stand inside a function type, a list or another type. `(W S J R)` in a signature is the generic type, not a tuple of four. |
| `tests/cases/strict/output_with_a_generic_type_in_parentheses.ridgun` | Under `--strict`, the result `=> (T3 A B C) Int` is two types separated by a space: a generic type and `Int`. The build passes and the program reads the pair. |

## Expected results (map to acceptance criteria)
- FR-COMP-008 AC-1 → partly: `output_with_a_generic_type_in_parentheses.ridgun` proves that a result of two space-separated types builds and runs as a pair, with a parenthesized type as one of them. `function_type_in_a_type_gives_a_pair.ridgun` uses `=> Int Int` for a function that a `(S J => (S, R))` field accepts. Missing: the example of the criterion (four results, one of them a list of pairs) and a direct comparison with the comma form of a result.
- FR-COMP-008 AC-2 → not proven by an automated test of this TS. No case of this TS has a list type with space-separated element types. No unmarked case names this criterion.
- FR-COMP-008 AC-3 → partly: `function_type_in_a_type_gives_a_pair.ridgun` proves the exception of the statement, point 3: parentheses with `=>` are a function type, and its result `S R` is a pair. `generic_record_with_parameters_inside_other_types.ridgun` and `output_with_a_generic_type_in_parentheses.ridgun` prove that a generic type with its arguments in parentheses is not a tuple. Missing: the tuple types `(A B)` and `(Int [String String] String)` of the criterion, in a parameter, a result and a nested position.
- FR-COMP-008 AC-4 → partly: `function_type_in_a_type_gives_a_pair.ridgun` and `generic_record_with_parameters_inside_other_types.ridgun` prove that the comma form `(S, R)` and the parameter type `(Int, Int)` keep working, inside a type and in a parameter. Missing: `stable check` and `stable test` on existing code, and a comma tuple as a result (strict mode refuses it, see below).
- beyond the criteria → the three cases prove the rule for generic types: a type name with its arguments, in parentheses, is one type. FR-COMP-008 does not state it; the `source:` lines name the libs report of 2026-11-21.
- `tests/cases/strict/the_output_alone_in_parentheses_is_said_as_written_in_parentheses.ridgun` → the strict pass over headers: an output alone in one group of parentheses is refused with the form to write, not as a tuple with commas (FINDINGS A150).
- `tests/cases/strict/an_output_that_is_a_type_with_arguments_is_written_without_parentheses.ridgun` → FR-COMP-008 AC-3, partly: a type with its arguments, a list among them, written as the output without parentheses, alone and beside another type, under `--strict`.

## The checks of the signatures over S (1.1.68.59, 08 step 1h)
`--strict` reads the signatures of S (front/check/strict), every kind of them, and says each fault at the word or the type it is about, in the function named as the program writes it. `sh tests/runtime/run-strict.sh`:

| Check | Aspect | Expected |
|---|---|---|
| `test strict` e1, e2 | result, errors | each word of a name written with `_`, at its word |
| `test strict` e3, e4, e9 | result, errors | a result alone in parentheses, at the parentheses; a tuple with commas as the first result, at the tuple |
| `test strict` e5, e6 | result | `op ::`, `arch ::` and `idem ::` signatures are read the same way |
| `test strict` e7, e8 | neighbours | `=> ()`, `=> [Int, Int]`, `=> (Box Int) Int`, a function type, `=> Maybe (Int, Int)`, a type and a right signature give nothing |
| the unit built twice | targets | the same checks pass for LLVM and for the x86-64 encoder |
| `ridgunc check --strict` of the compiler | context | 0 errors: the compiler keeps every check of the mode |
| n lines of signatures, n = 10 000, 20 000, 30 000 | speed, memory | the diagnostics grow by one step; the instructions and the peak grow as n (growth.sh) |

`header_error_after_many_functions_is_reported.ridgun` expects the place and the name as written (`main.ridgun:16:24 in function 'last pair'`); up to 1.1.68.58 the error had no place and named `'last_pair'`, the spelling of the compiler.

## Not covered here (to avoid duplication)
- see TS-COMP-009 for agents whose step has the form `S M => S R`.
- see TS-COMP-017 for constructor patterns inside tuples.
- see TS-COMP-025 for opaque types.
- Sequence masks on tuples belong to FR-COMP-014; no TS of this folder has them yet.
- This TS has no case that expects a build error.

## Tests that got the marker on 2026-11-25
These files proved a criterion of this TS, or a point of its requirement, and carried no marker. They carry `@tests TS-COMP-008` now and are in `automated_in`. What each one proves, as it was written when the list was made:

- `tests/cases/strict/headers_of_every_form_pass_strict_mode.ridgun` → FR-COMP-008 AC-1 and AC-3, partly (several results, a function type, a list, a generic type in parentheses under `--strict`).
- `tests/cases/parallel/dag_values.ridgun` → FR-COMP-008 AC-1, partly (a tuple result written `=> Int Int`). Its first source is FR-COMP-003.
- `tests/cases/strict/tuple_return_fails.ridgun` → FR-COMP-008 statement point 1 under `--strict` (a comma tuple as result is refused); no criterion states it.
- `tests/cases/strict/header_error_after_many_functions_is_reported.ridgun` → the strict pass over headers; no criterion of FR-COMP-008 states it.
- `tests/cases/tuples/mask_length_long_fails.ridgun`, `tests/cases/tuples/mask_length_short_fails.ridgun`, `tests/cases/tuples/mask_out_of_range_fails.ridgun`, `tests/cases/tuples/mask_type_mismatch_fails.ridgun` → they name FR-COMP-008 point 3 and FR-COMP-014 point 3. They prove sequence masks, which is FR-COMP-014; no criterion of FR-COMP-008 states it.
