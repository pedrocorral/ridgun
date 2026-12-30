---
id: TS-COMP-041
title: The column of a line ends guards and alternatives
level: functional
covers: [FR-COMP-041]
status: automated
automated_in:
  - tests/cases/syntax/a_store_on_the_line_of_its_option_is_said_once_and_there.ridgun
  - tests/cases/adts/a_type_named_unknown_is_a_type_like_any_other.ridgun
  - tests/cases/syntax/a_declaration_error_and_a_type_error_are_both_said.ridgun
  - tests/cases/syntax/a_group_that_does_not_close_is_said_at_its_own_opener.ridgun
  - tests/cases/layout/the_column_of_a_line_ends_guards_and_alternatives.ridgun
  - tests/cases/layout/options_indented_with_tabs_end_where_the_column_says.ridgun
  - tests/cases/layout/options_ended_by_the_column_keep_their_memory.ridgun
  - tests/cases/layout/a_written_closer_does_not_build.ridgun
  - tests/cases/layout/a_written_parallel_closer_does_not_build.ridgun
  - tests/cases/layout/a_result_at_the_column_of_its_arrow_does_not_build.ridgun
  - tests/cases/layout/a_body_at_the_column_of_its_head_does_not_build.ridgun
  - tests/cases/strict/options_ended_by_the_column_pass_strict_mode.ridgun
  - tests/cases/syntax/ (the cases of point 10: groups; of point 11: a token that starts nothing)
  - tests/runtime/run-stable.sh
  - tests/runtime/run-parse-time.sh
---
# TS-COMP-041 — The column of a line ends guards and alternatives

| Case | AC | What it holds |
|---|---|---|
| `layout/the_column_of_a_line_ends_guards_and_alternatives` | AC 1, 2, 3, 4, 6 (result, neighbours, context, targets) | options of one and several lines; a block in an option, then the next option; nested lists ending with otherwise, a name and a constructor, then an outer option; one line that leaves two levels; a statement after a list; guards after statements; several `\|` on one line; a lambda of options over several lines; `\|\|` lines then a statement; comments and blank lines between options; a one-line `type` with `\|`; a line continued in parentheses. Both back ends; the cases-as-a-dependency check runs it from a library |
| `layout/options_indented_with_tabs_end_where_the_column_says` | AC 6 (result, neighbours) | lines indented with tabs (a tab moves to the next multiple of 8) end their options where the column says |
| `layout/options_ended_by_the_column_keep_their_memory` | AC 1, 4 (memory, speed) | a million calls through guards of several lines after statements: at most 20 MB and 4 s |
| `layout/a_written_closer_does_not_build`, `layout/a_written_parallel_closer_does_not_build` | AC 5 (errors) | a written `\|.` and a written `\|\|.` stop the build: "is not part of the language" |
| `layout/a_result_at_the_column_of_its_arrow_does_not_build`, `layout/a_body_at_the_column_of_its_head_does_not_build` | AC 5 (errors) | a result at the column of its `=>` line, and a body at the column of its head, stop the build: "starts further right than that line" |
| `alternatives/an_alternative_after_otherwise_does_not_build` (TS-COMP-038) | AC 5 (errors) | a `\|` line after `\| otherwise =>` at its column does not build |
| `strict/options_ended_by_the_column_pass_strict_mode` | AC 2, 4 (context, result) | `--strict` takes guards after statements, alternatives that end with a name, and `\|\|` lines followed by a statement |
| `tests/runtime/run-stable.sh` (fmtdot, fmttotal, fmtlift) | AC 7 (result, errors, neighbours) | `stable format` drops every `\|.` (two on one line too), moves results written left of their `=>` or `->` with their lines, keeps the next option in place; a second run changes nothing; the text with `\|.` does not build and the formatted one gives the values |
| `tests/runtime/run-parse-time.sh` (8) | AC 1 (speed, memory) | 2000 functions with guards of several lines, nested, after statements: the phase "parse" at most 3 times that of 1000 plus 300 ms; the memory at most 3 times plus 100 MB |
| `tests/runtime/run-parse-time.sh` (9) | AC 8 (speed, neighbours) | the phase "tokenize": the functions of (8) at 2000 and 4000, the same bound, and 4000 within 2 s (1.1.19 took 7.3 s for 2000); the functions of one family of (1), without options, at 2000 and 4000, the same bound |
| `syntax/a_group_left_open_at_the_end_of_its_line_does_not_build`, `syntax/a_list_cut_after_a_comma_does_not_build`, `syntax/a_call_cut_after_an_argument_does_not_build` | AC 9 (errors, context, neighbours) | a `(` or `[` whose line ends before its closer stops the build at the place of the opener: `echo ("x"`, a list cut after a comma, a call cut after an argument |
| `syntax/a_group_closed_by_another_closer_does_not_build`, `syntax/a_pattern_group_left_open_does_not_build`, `syntax/a_type_group_left_open_does_not_build`, `syntax/a_tensor_type_with_a_word_it_does_not_take_does_not_build` | AC 9 (errors, context) | `(1 + 2]` names the `]`; a pattern `(Some n =` names the `=`; a type `(Maybe Int => Int` in a signature, and a tensor type with a `+`, stop at their opener; one error each |
| `syntax/groups_that_go_on_where_their_expression_does_build` | AC 4, 9 (result, neighbours, targets) | groups that go on after an operator, after `=>` with a block, before a `->` line and before `\|` lines; lists, tuples, a list of lists; tuple, cons and constructor patterns in parentheses; a tensor type and a tensor pattern; a function type in a signature: every value printed on both back ends |
| `tests/runtime/run-parse-time.sh` (19) | AC 9 (speed, memory, result) | 1000 and 2000 functions with groups in their signatures, patterns and bodies: the phase "parse" of 2000 at most 3 times that of 1000 plus 300 ms, the memory as in 5, the total printed (1.1.47: 1613 and 807 ms, as 1.1.46) |
| `syntax/a_group_that_does_not_close_is_said_at_its_own_opener` | AC 9 (errors, context) | in `echo (id (1 + 2]))` the error is at the inner `(` and names the `]`; the outer `(` closes as written (1.1.55, FINDINGS A154: up to 1.1.54 the outer `(` was said, with "the line ends before its ')'") |
| `syntax/a_token_that_starts_no_expression_does_not_build` | AC 10 (errors, context) | `x = ]` is one error at the `]`, and the error list ends after it (1.1.49, FINDINGS A147) |
| `syntax/a_missing_item_of_a_list_is_said_once_at_its_comma` | AC 10 (errors, neighbours) | `[1, , 2]` is one error at the second comma; the comma is left to the list, which closes |
| `syntax/a_token_that_starts_no_type_does_not_build`, `syntax/a_result_type_that_is_a_number_does_not_build`, `syntax/a_signature_without_its_result_does_not_build` | AC 10 (errors, context) | a comma for a parameter type, a number for the result, the end of the line after `=>` |
| `syntax/a_variant_that_starts_with_no_constructor_does_not_build`, `syntax/an_argument_of_a_constructor_that_starts_no_type_does_not_build` | AC 10 (errors, context) | a number where a variant starts; a comma among the arguments of a constructor, said in its type |
| `syntax/a_list_pattern_of_elements_is_said_once` | AC 10 (errors, neighbours) | `[m]` in a constructor is one error; the next clause and the next function are read (FINDINGS A148) |
| `syntax/the_forms_that_start_an_expression_a_type_and_a_variant_build` | AC 10 (result, neighbours, targets) | `()`, `[]`, tuples, lists, a lambda, a row of a tensor, the types `()`, `[Int]`, `(Int, Int)`, `(Int => Int)`, `Tensor[U32 * 4]`, `Maybe Int`, constructors with and without arguments give their values on both back ends |
| `adts/a_type_named_unknown_is_a_type_like_any_other` | AC 11 (result, neighbours, targets, memory, speed) | A type `Unknown`, a constructor `Unknown` of another type and a function `unknown` are names like any other: built, matched a million times in 20 MB and 4 s, on LLVM and x86-64 (FINDINGS A166, ADR-0042) |
| `syntax/a_declaration_error_and_a_type_error_are_both_said` | AC 11 (errors, neighbours) | A type declaration that cannot be read is an error of the file at its token; the functions after it are still checked and their errors said (ADR-0042 point 3) |
| the dependents (by hand, 1.1.11) | AC 7 | the compiler, `stable`, libs and Solstice build after `stable format`; formatting the compiler sources gives the same compiler |

## Not covered
- Point 11 (1.1.49): an error outside a group may give a second one: `x = 1 + ]` says the operand missing and the `]`; a type whose variant is refused is not declared, so its uses say `undefined variable` too.
- A `type` declared over several lines does not exist in the language (1.1.10 refuses it too); no case.
- A group left open in a tensor pattern (`(Tensor[U8 * n t)`): the readers of tensor patterns ask for their closers (`parse tensor pat dims`, `finish tensor pat with inner`), with no case of their own.
- The errors after the first one: a line cut inside a group leaves its next line, which is read as a statement of its own and may give one more error (`3)` gives "unknown or invalid top-level declaration near ')'").
