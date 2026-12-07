---
id: TS-COMP-041
title: The column of a line ends guards and alternatives
level: functional
covers: [FR-COMP-041]
status: automated
automated_in:
  - tests/cases/layout/the_column_of_a_line_ends_guards_and_alternatives.ridgun
  - tests/cases/layout/options_indented_with_tabs_end_where_the_column_says.ridgun
  - tests/cases/layout/options_ended_by_the_column_keep_their_memory.ridgun
  - tests/cases/layout/a_written_closer_does_not_build.ridgun
  - tests/cases/layout/a_written_parallel_closer_does_not_build.ridgun
  - tests/cases/layout/a_result_at_the_column_of_its_arrow_does_not_build.ridgun
  - tests/cases/layout/a_body_at_the_column_of_its_head_does_not_build.ridgun
  - tests/cases/strict/options_ended_by_the_column_pass_strict_mode.ridgun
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
| the dependents (by hand, 1.1.11) | AC 7 | the compiler, `stable`, libs and Solstice build after `stable format`; formatting the compiler sources gives the same compiler |

## Not covered
- A `type` declared over several lines does not exist in the language (1.1.10 refuses it too); no case.
