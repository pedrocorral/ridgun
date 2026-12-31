---
id: TS-COMP-005
title: Operator words and keywords are valid words of a function name, and a function of the program wins over a builtin of the same name
level: functional
covers: [FR-COMP-005, FR-COMP-007, FR-COMP-050]
status: automated
automated_in:
  - tests/cases/names/a_field_named_as_the_first_word_of_a_function_reads_both_ways.ridgun
  - tests/cases/names/a_module_is_read_by_its_own_name_before_one_it_exports.ridgun
  - tests/cases/names/a_module_of_a_program_called_prelude_is_its_own.ridgun
  - tests/cases/names/a_parameter_named_as_the_first_word_of_a_function_that_comes_through_an_import.ridgun
  - tests/cases/parallel/eight_lines_that_share_one_list_write_a_tensor_of_it.ridgun
  - tests/cases/parallel/lines_beside_others_write_a_tensor_of_values.ridgun
  - tests/cases/names/a_line_of_parallel_work_with_the_name_of_a_function_does_not_build.ridgun
  - tests/cases/names/a_name_given_a_value_with_the_name_of_a_function_does_not_build.ridgun
  - tests/cases/names/a_name_that_is_one_word_of_a_function_builds.ridgun
  - tests/cases/names/a_name_that_may_change_with_the_name_of_a_function_does_not_build.ridgun
  - tests/cases/names/a_name_with_that_of_a_function_that_takes_an_argument_does_not_build.ridgun
  - tests/cases/names/a_parameter_of_a_lambda_with_the_name_of_a_function_does_not_build.ridgun
  - tests/cases/names/a_parameter_that_is_a_function_with_the_name_of_a_function_does_not_build.ridgun
  - tests/cases/names/a_parameter_with_the_name_of_a_function_does_not_build.ridgun
  - tests/cases/names/a_value_piped_to_the_words_of_a_module_is_the_first_operand_of_its_name.ridgun
  - tests/cases/names/a_word_of_a_pattern_with_the_name_of_a_function_does_not_build.ridgun
  - tests/cases/runtime/a_program_holds_the_functions_of_the_runtime_it_calls_and_no_other.ridgun
  - tests/cases/names/two_modules_that_declare_one_name_each_call_their_own.ridgun
  - tests/cases/names/a_function_two_modules_declare_is_said_by_its_name.ridgun
  - tests/cases/names/an_error_inside_a_function_two_modules_declare_names_it_as_written.ridgun
  - tests/cases/names/an_unimported_constructor_in_a_pattern_is_said_at_it.ridgun
  - tests/cases/names/a_name_two_imported_modules_give_is_said_at_its_place.ridgun
  - tests/cases/names/an_unimported_field_of_a_record_update_is_said_in_its_function.ridgun
  - tests/cases/names/an_unimported_type_in_a_field_is_said_in_its_type.ridgun
  - tests/cases/names/a_value_of_a_module_not_imported_is_said_as_written.ridgun
  - tests/cases/names/names_read_through_the_tiers_call_their_declarations_a_million_times.ridgun
  - src/test/ridgun/test basics.ridgun
  - src/test/ridgun/test core language.ridgun
  - src/test/ridgun/test lib and plugins.ridgun
  - tests/cases/adts/expand_and_merge.ridgun
  - tests/cases/adts/clauses_written_again_for_a_name_that_ends_in_on_and_a_value_are_joined.ridgun
  - tests/cases/adts/a_variant_no_declaration_of_an_operator_on_a_value_takes_does_not_build.ridgun
  - tests/cases/adts/expand_record.ridgun
  - tests/cases/adts/shared_constructors.ridgun
  - tests/cases/adts/type_name_variants.ridgun
  - tests/cases/names/a_lambda_takes_with_as_a_parameter_name.ridgun
  - tests/cases/names/a_local_with_an_underscore_is_the_same_name_inside_a_lambda_and_a_parallel_block.ridgun
  - tests/cases/names/a_name_with_an_underscore_and_no_local_of_it_is_read_the_same_inside_a_lambda.ridgun
  - tests/cases/names/not_and_with_in_function_names.ridgun
  - tests/cases/names/operator_words_in_function_names.ridgun
  - tests/cases/names/space_fn_called_with_underscore_fails.ridgun
  - tests/cases/names/the_names_a_lambda_binds_and_the_names_it_sees_are_spelled_once.ridgun
  - tests/cases/names/underscore_fn_called_with_space_fails.ridgun
  - tests/cases/names/underscore_variables_allowed_in_strict.ridgun
  - tests/cases/names/user_function_shadows_builtin_of_same_name.ridgun
  - tests/cases/strict/underscore_builtin_call_fails.ridgun
  - tests/cases/strict/underscore_call_fails.ridgun
  - tests/cases/strict/underscore_calls_in_several_functions_are_all_reported.ridgun
  - tests/cases/strict/underscore_in_an_op_declaration_fails.ridgun
  - tests/cases/strict/underscore_name_fails.ridgun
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
| `tests/cases/names/combinations_01.ridgun` to `combinations_20.ridgun` | Written by `tests/gen/names-combinations.sh` (seeds 1 to 20, the same output for the same seed): names made of the same few words, among them the operator words `not`, `or`, `and`, `xor` as words of the program's own names next to the compiler's operators; one name of up to 20 words, names that are pieces of it, other names (some with an operand before their first word), locals named with those words, and many sums of two to four calls. Every function returns its number times 1000 plus the sum of i times its operand i, so the output says which name each call reached and with which operands in which order. Seeds 1 to 3 have a name of 20 words. Not covered: names of more than 20 words, names across modules, operators other than `+` between the calls. |
| `tests/cases/names/a_name_is_one_operand_of_a_constructor_and_a_pipe_placeholder_takes_the_value.ridgun` | A name of several words among the operands of a constructor is one operand; a name that starts with `agent`, and one with `or` and `agent` inside, are names, not the form or the operator; `a -> f x _` puts the value at `_`. |
| `tests/cases/names/user_function_shadows_builtin_of_same_name.ridgun` | The program defines `rename path` and `remove file`, which are names of builtins. Its own functions run when called directly, from another function and as a value given to `map`. The builtin `str len` keeps working. |
| `src/test/ridgun/test core language.ridgun` | Unit suite (run by `bin/stable test`), section "FR-COMP-005": a constructor `Error` shared by two types (`describe parse`, `describe db`), `Var` and `Lit` shared by two types, a type extended with `expand type` (`format app err`), bare type variants (`describe something`), and function names of several words. |
| `src/test/ridgun/test lib and plugins.ridgun` | Unit suite (run by `bin/stable test`), section "FR-COMP-007": `sys os`, `sys arch`, the duration literals, `sys open mode`, `sys open`, `sys write fd`, `sys read fd`, `sys close`, `sys getpid`, `sys call`, `sys kill`, `sys terminate`, `sys pipe`, `sys waitpid`, `sys poll`, and `with timeout` with `sys deadline ms` and `sys remaining ms` (an inner longer timeout takes the outer deadline). |
| `src/test/ridgun/test basics.ridgun` | Unit suite (run by `bin/stable test`) with a file name of two words: functions with names of several words (`match real val`, `match list shape`, `sum tuple3`) and 26 calls of `assert equals` on arithmetic, patterns on `Int`, `Real`, `Bool`, lists and tuples, and `::` on lists. |
| `tests/cases/names/an_unimported_constructor_in_a_pattern_is_said_at_it.ridgun` | A constructor of a pattern only a module not imported has is said at the constructor, as a name not imported (ADR-0042 point 6; up to 1.1.58 "unknown constructor") (errors, context) |
| `tests/cases/names/a_name_two_imported_modules_give_is_said_at_its_place.ridgun` | A name two imported modules give is said at its place in its function (ADR-0042 point 6) (errors, context, neighbours) |
| `tests/cases/names/an_unimported_field_of_a_record_update_is_said_in_its_function.ridgun` | A field of a record update only a module not imported has is said in the function of the update (ADR-0042 point 6) (errors, context) |
| `tests/cases/names/an_unimported_type_in_a_field_is_said_in_its_type.ridgun` | A type of a field only a module not imported has is said by the type that writes it (ADR-0042 points 5 and 6) (errors, context) |
| `tests/cases/names/a_value_of_a_module_not_imported_is_said_as_written.ridgun` | A name without arguments of a module not imported is said as written, at its place (FINDINGS A131) (errors, context) |
| `tests/cases/names/names_read_through_the_tiers_call_their_declarations_a_million_times.ridgun` | Functions, constructors and fields of the module itself, of an imported module and of one it exports reach their declarations; a million calls in 20 MB and 4 s on LLVM and x86-64 (result, neighbours, targets, memory, speed) |
| `tests/cases/names/a_function_two_modules_declare_is_said_by_its_name.ridgun` | A call of a function two modules declare says the name its declaration wrote (FINDINGS A167) (errors, context, neighbours) |
| `tests/cases/names/an_error_inside_a_function_two_modules_declare_names_it_as_written.ridgun` | An error inside a function two modules declare is held by the name its declaration wrote, not its key (FINDINGS A167) (errors, context) |
| `tests/cases/names/two_modules_that_declare_one_name_each_call_their_own.ridgun` | Two modules declare one name: the own one by its name, the other by its module, each reaches its declaration on LLVM and x86-64 (FINDINGS A167) (result, targets) |

## Expected results (map to acceptance criteria)
- FR-COMP-005 AC-1 → `tests/cases/adts/shared_constructors.ridgun` (two types share `Error`; calls and patterns take the one of the expected type). `test core language.ridgun` asserts the same for `Error`, `Var` and `Lit` (`describe parse`, `describe db`, `expr name`, `pat name`).
- FR-COMP-005 AC-2 → `tests/cases/adts/expand_and_merge.ridgun` (new constructors of a sum type) and `tests/cases/adts/expand_record.ridgun` (new fields of a record, with their accessors and `with`). `test core language.ridgun` asserts both (`format app err` with `AuthError` and `DbError`; the field `tls` of an expanded record).
- FR-COMP-005 AC-3 → `tests/cases/adts/expand_and_merge.ridgun` (the clauses of a second `fn ::` declaration come before the catch-all of the first). `test core language.ridgun` asserts it with `describe something` after `expand type Something = Bool`.
- FR-COMP-005 AC-4 → `tests/cases/adts/type_name_variants.ridgun`; `test core language.ridgun` (`describe something` with `"admin"`, `"hej"`, `String "explicit"`, `0`, `42`, `Int 99`, a `MyStruct`).
- FR-COMP-005 AC-5 → partly: `not_and_with_in_function_names.ridgun` and `operator_words_in_function_names.ridgun` prove multi-word `fn ::` names, with the hard words (operator words and keywords), under `--strict`. `user_function_shadows_builtin_of_same_name.ridgun` calls the builtin `str len` with a space. `test basics.ridgun` and `test core language.ridgun` are suites with spaces in their file names and call `assert equals`; `test lib and plugins.ridgun` calls `read file`. That these suites pass `stable check` and `stable test` is the run of `bin/stable test` on the repository, not an assertion inside a test.
- FR-COMP-007 AC-1 → `test lib and plugins.ridgun` (`250_ms` is `250`, `3_s` is `3000`, `2_min` is `120000`).
- FR-COMP-007 AC-2 → partly: `test lib and plugins.ridgun` asserts, on the Linux x86-64 machine of the run, `sys os == Linux`, `sys arch == X86_64`, patterns on the constructors of `SysOs` and `SysArch`, `sys open mode`, `sys open` with flags, `sys write fd`, `sys read fd` (parts and end of file), `sys close`, `sys poll` on a file that can be read, `sys getpid`, `sys call`, `sys kill` with signal 0, `sys terminate` on a pid that does not exist (a negative number), `sys deadline ms` and `sys remaining ms`. `syscall_variadic_padding_and_agent_dce.ridgun` proves `sys call` with 1 to 7 arguments. Only the form with spaces is used; ARM64 and the other systems are not run.
- FR-COMP-007 AC-3 → partly: `test lib and plugins.ridgun` (`run pal timeout block`): inside `with timeout 500_ms do` the deadline is set and the time left is between 0 and 500; an inner `with timeout 2_s do` keeps the outer deadline; after the block `sys deadline ms` is `0` and `sys remaining ms` is `-1` again; `sys poll` runs inside the block. The form `with region <bytes>, timeout <ms> do` is not in the suite.
- FR-COMP-007 AC-4 → partly: the tests the criterion asks for are the section "FR-COMP-007" of `test lib and plugins.ridgun` (see AC-1 to AC-3). `sys poll` with a timeout of `0` is not in it. The part of the criterion about `docs/lang/pal-and-system-libraries.md` and `tools/harness/` is about documents; no test reads them.
- FR-COMP-007 AC-5 → `user_function_shadows_builtin_of_same_name.ridgun` (LLVM and x86-64, the two builds of the runner).
- beyond the criteria → the two cases of name words prove that the same words keep their meaning as operators, as negation and as record update outside a name. No criterion states this; the `source:` lines name spec.md ("Every lowercase token in a top-level signature is part of the function name").
- beyond the criteria → the generated cases (`combinations_*.ridgun`) prove the reading of ADR-0031 rules 2 to 4 at scale: the longest name written whole at each place, with operator words inside names and locals named with the same words (the user, 2026-12-09: a test names no operator except as a function of the compiler next to those of the program).
- `tests/cases/names/a_local_with_an_underscore_is_the_same_name_inside_a_lambda_and_a_parallel_block.ridgun`, `tests/cases/names/the_names_a_lambda_binds_and_the_names_it_sees_are_spelled_once.ridgun`, `tests/cases/names/a_name_with_an_underscore_and_no_local_of_it_is_read_the_same_inside_a_lambda.ridgun` → ADR-0031 rule 4 (a `_` written in a bound name is part of its spelling, once): a name with a `_` is the same name inside a lambda and a `||` block as outside them (FINDINGS A151).

## Not covered here (to avoid duplication)
- see TS-COMP-007 for a parameter whose name is the prefix of a function name with `_`.
- see TS-COMP-011 for long names that differ in the middle, and for a function named like a parameter of other functions.
- see TS-COMP-017 for constructor patterns in tuples (it also names FR-COMP-005).
- see TS-UNIT-001 for an unknown constructor in a pattern (it names FR-COMP-005).
- see TS-VM-002 for the builtins `remove file`, `remove dir` and `rename path` themselves, and TS-COMP-022 for the other tests that name FR-COMP-007.
- see TS-COMP-024 for names of the prelude that lose to local definitions.
- The PAL primitives and `with timeout` of FR-COMP-007 (AC-1 to AC-4) are in this TS through the unit suite `test lib and plugins.ridgun`; no case of `tests/cases/` has them.

## Tests that got the marker on 2026-11-25
These files proved a criterion of this TS, or a point of its requirement, and carried no marker. They carry `@tests TS-COMP-005` now and are in `automated_in`. What each one proves, as it was written when the list was made:

- `tests/cases/adts/shared_constructors.ridgun` → FR-COMP-005 AC-1.
- `tests/cases/adts/expand_and_merge.ridgun` → FR-COMP-005 AC-2, AC-3.
- `tests/cases/adts/clauses_written_again_for_a_name_that_ends_in_on_and_a_value_are_joined.ridgun` → FR-COMP-005 AC-3: the clauses of a second `op ::` whose name has the word `on` join the first; `on` names a processor in a clause of `arch` alone.
- `tests/cases/adts/a_variant_no_declaration_of_an_operator_on_a_value_takes_does_not_build.ridgun` → FR-COMP-005 AC-3 with ADR-0040: the variant no declaration takes is said.
- `tests/cases/adts/expand_record.ridgun` → FR-COMP-005 AC-2.
- `tests/cases/adts/type_name_variants.ridgun` → FR-COMP-005 AC-4.
- `tests/cases/names/space_fn_called_with_underscore_fails.ridgun` → FR-COMP-005 statement point 5 (a space is not `_`); AC-5 does not state it.
- `tests/cases/names/underscore_fn_called_with_space_fails.ridgun` → FR-COMP-005 statement point 5; AC-5 does not state it.
- `tests/cases/names/underscore_variables_allowed_in_strict.ridgun` → FR-COMP-005 statement point 5 (`_` in variables under `--strict`); AC-5 does not state it.
- `tests/cases/strict/underscore_builtin_call_fails.ridgun` → FR-COMP-005 statement point 5 (`--strict` refuses `_` in a builtin call); AC-5 does not state it.
- `tests/cases/strict/underscore_call_fails.ridgun` → FR-COMP-005 statement point 5; AC-5 does not state it.
- `tests/cases/strict/underscore_name_fails.ridgun`, `tests/cases/strict/underscore_in_an_op_declaration_fails.ridgun`, `tests/cases/strict/underscore_calls_in_several_functions_are_all_reported.ridgun` → FR-COMP-005 statement point 5. Their `source:` lines name no requirement.
- `src/test/ridgun/test core language.ridgun` → FR-COMP-005 AC-1 to AC-4 (its section "FR-COMP-005") and AC-5 (a suite file name with spaces). It carried `@tests FR-COMP-005`; the line is `@tests TS-COMP-005` now.
- `src/test/ridgun/test lib and plugins.ridgun` → FR-COMP-007 AC-1 to AC-4. It carried `@tests FR-COMP-007`, a requirement id in the place of a TS id; the line is `@tests TS-COMP-005` now.
- `src/test/ridgun/test basics.ridgun` → FR-COMP-005 AC-5 (a suite file name with a space, names of several words, `assert equals`). It names no requirement.
- `tests/cases/functions/syscall_variadic_padding_and_agent_dce.ridgun` → FR-COMP-007 AC-2, partly (`sys call` with 1 to 7 arguments).
- the cases `tests/cases/names/*_with_the_name_of_a_function_does_not_build.ridgun` and `a_name_with_that_of_a_function_that_takes_an_argument_does_not_build.ridgun` → FR-COMP-050 AC1 to AC3, one for each place that binds a variable; `a_name_that_is_one_word_of_a_function_builds.ridgun` → AC4.
