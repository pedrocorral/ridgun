---
id: TS-COMP-005
title: Operator words and keywords are valid words of a function name, and a function of the program wins over a builtin of the same name
level: functional
covers: [FR-COMP-005, FR-COMP-007]
status: automated
automated_in:
  - tests/cases/names/not_and_with_in_function_names.ridgun
  - tests/cases/names/operator_words_in_function_names.ridgun
  - tests/cases/names/user_function_shadows_builtin_of_same_name.ridgun
---
# TS-COMP-005 — Words of function names, and user names over builtins

## Preconditions / fixtures
- The compiler `bin/ridgunc` is built (or `RIDGUNC` names another build).
- The LLVM tools (`opt`, `llc`) and `ld` are installed. The runner builds each case for LLVM and for the pure x86-64 encoder (`--target x86_64-elf`).
- Run the group: `sh tests/run-groups.sh names`.
- Run the same cases for WebAssembly: `FLAGS=--wasm sh tests/run-groups.sh names`.
- Every build of these three cases uses `--strict`.

## Steps / inputs
| Test file | What it checks |
|---|---|
| `tests/cases/names/not_and_with_in_function_names.ridgun` | `not` and `with` are words of a function name at any position, and calls of such functions work. In other places `not` negates and `with` updates a record. |
| `tests/cases/names/operator_words_in_function_names.ridgun` | `and`, `or`, `xor`, `not`, `shl`, `shr`, `rotl` and `rotr` are words of a function name at any position, and calls of such functions work. The same words are operators in other places. |
| `tests/cases/names/user_function_shadows_builtin_of_same_name.ridgun` | The program defines `rename path` and `remove file`, which are names of builtins. Its own functions run when called directly, from another function and as a value given to `map`. The builtin `str len` keeps working. |

## Expected results (map to acceptance criteria)
- FR-COMP-005 AC-1 → not proven by an automated test of this TS. The unmarked case `tests/cases/adts/shared_constructors.ridgun` proves it.
- FR-COMP-005 AC-2 → not proven by an automated test of this TS. The unmarked cases `tests/cases/adts/expand_and_merge.ridgun` and `tests/cases/adts/expand_record.ridgun` prove it.
- FR-COMP-005 AC-3 → not proven by an automated test of this TS. The unmarked case `tests/cases/adts/expand_and_merge.ridgun` proves it.
- FR-COMP-005 AC-4 → not proven by an automated test of this TS. The unmarked case `tests/cases/adts/type_name_variants.ridgun` proves it.
- FR-COMP-005 AC-5 → partly: `not_and_with_in_function_names.ridgun` and `operator_words_in_function_names.ridgun` prove multi-word `fn ::` names, with the hard words (operator words and keywords), under `--strict`. `user_function_shadows_builtin_of_same_name.ridgun` calls the builtin `str len` with a space. Missing: the calls `assert equals` and `read file`, and the suite file names with spaces under `stable check` and `stable test`.
- FR-COMP-007 AC-1 → not proven by an automated test of this TS.
- FR-COMP-007 AC-2 → not proven by an automated test of this TS.
- FR-COMP-007 AC-3 → not proven by an automated test of this TS.
- FR-COMP-007 AC-4 → not proven by an automated test of this TS. The unmarked suite `src/test/ridgun/test lib and plugins.ridgun` has the section "FR-COMP-007" with the PAL primitives and `with timeout`; it is the suite the requirement names under "Tested by".
- FR-COMP-007 AC-5 → `user_function_shadows_builtin_of_same_name.ridgun` (LLVM and x86-64, the two builds of the runner).
- beyond the criteria → the two cases of name words prove that the same words keep their meaning as operators, as negation and as record update outside a name. No criterion states this; the `source:` lines name spec.md ("Every lowercase token in a top-level signature is part of the function name").

## Not covered here (to avoid duplication)
- see TS-COMP-007 for a parameter whose name is the prefix of a function name with `_`.
- see TS-COMP-011 for long names that differ in the middle, and for a function named like a parameter of other functions.
- see TS-COMP-017 for constructor patterns in tuples (it also names FR-COMP-005).
- see TS-UNIT-001 for an unknown constructor in a pattern (it names FR-COMP-005).
- see TS-VM-002 for the builtins `remove file`, `remove dir` and `rename path` themselves, and TS-COMP-022 for the other tests that name FR-COMP-007.
- see TS-COMP-024 for names of the prelude that lose to local definitions.
- The PAL primitives and `with timeout` of FR-COMP-007 (AC-1 to AC-4) have no TS yet.

## Tests without a marker that belong here
- `tests/cases/adts/shared_constructors.ridgun` → FR-COMP-005 AC-1.
- `tests/cases/adts/expand_and_merge.ridgun` → FR-COMP-005 AC-2, AC-3.
- `tests/cases/adts/expand_record.ridgun` → FR-COMP-005 AC-2.
- `tests/cases/adts/type_name_variants.ridgun` → FR-COMP-005 AC-4.
- `tests/cases/names/space_fn_called_with_underscore_fails.ridgun` → FR-COMP-005 statement point 5 (a space is not `_`); AC-5 does not state it.
- `tests/cases/names/underscore_fn_called_with_space_fails.ridgun` → FR-COMP-005 statement point 5; AC-5 does not state it.
- `tests/cases/names/underscore_variables_allowed_in_strict.ridgun` → FR-COMP-005 statement point 5 (`_` in variables under `--strict`); AC-5 does not state it.
- `tests/cases/strict/underscore_builtin_call_fails.ridgun` → FR-COMP-005 statement point 5 (`--strict` refuses `_` in a builtin call); AC-5 does not state it.
- `tests/cases/strict/underscore_call_fails.ridgun` → FR-COMP-005 statement point 5; AC-5 does not state it.
- `tests/cases/strict/underscore_name_fails.ridgun`, `tests/cases/strict/underscore_in_an_op_declaration_fails.ridgun`, `tests/cases/strict/underscore_calls_in_several_functions_are_all_reported.ridgun` → FR-COMP-005 statement point 5. Their `source:` lines name no requirement.
- `src/test/ridgun/test core language.ridgun` → FR-COMP-005 AC-5 (a suite file name with spaces). This TS did not check which other criteria it proves.
- `src/test/ridgun/test lib and plugins.ridgun` → FR-COMP-007 AC-1 to AC-4. It carries `@tests FR-COMP-007`, a requirement id in the place of a TS id.
- `tests/cases/functions/syscall_variadic_padding_and_agent_dce.ridgun` → FR-COMP-007 AC-2, partly (`sys call` with 1 to 7 arguments).
- `tests/cases/names/local_named_like_a_shadowed_builtin.ridgun` → FR-COMP-007 AC-5, a neighbour (a local named like a function that shadows a builtin). Its `source:` line names no requirement.
