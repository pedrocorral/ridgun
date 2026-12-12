---
id: ADR-0040
title: The clauses of a function and the alternatives on a value cover every value; the build checks it
status: accepted
date: 2026-12-12
supersedes:
  - FR-COMP-038 "Not included: a check at build time that the alternatives cover every case"
  - ADR-0039 rule 5, its last sentence, and FR-COMP-045 point 5 and AC-7 (a member that no clause takes builds and stops at run time)
  - FR-COMP-017 point 2 as a behaviour of a program that builds (it stays as a check of the compiler)
affects:
  - FR-COMP-046 (new), FR-COMP-038, FR-COMP-017, FR-COMP-045, ADR-0039
  - src/main/ridgun/lib/front/check/typecheck.ridgun or src/main/ridgun/lib/infer (the check runs on the checked types)
  - src/main/ridgun/lib/middle/lower/compiler.ridgun (`no match msg`: what is left of the run-time error)
  - tests/cases that read the run-time error today: functions/rg114_no_clause_matches_exits_with_error, alternatives/alternatives_that_match_nothing_stop_the_program, adts/a_member_no_clause_takes_stops_at_run_time, alternatives/guards_under_an_alternative_end_with_otherwise, syntax/a_keyword_is_no_local_name, functions/a_signature_without_a_clause_does_not_build
  - docs/lang/spec.md and docs/book (pattern matching), the note of the version that builds it
  - FINDINGS A153
---
# ADR-0040 — Clauses and alternatives cover every value

## Context
- A value that no clause takes, and a value that no alternative takes, build. When the program runs, it stops: "runtime error: no clause of function 'f' matches its arguments" (FR-COMP-017 point 2, RG-114).
- For alternatives, the message names the function the compiler made of them, `__rg_lambda_0`. The program has no function with that name (FINDINGS A153).
- Guards already cover every case: a guard block ends with `| otherwise =>` (FR-COMP-038, Guards 5).
- Patterns do not. FR-COMP-038 left out "a check at build time that the alternatives cover every case". ADR-0039 rule 5 (FR-COMP-045 point 5, AC-7) kept a union member that no clause takes as a stop at run time.
- Alternatives on the parameters are the clauses of the function (FR-COMP-038, Alternatives 12). Alternatives are built as a function of their own. So one rule must hold for both; otherwise the same choice is checked when written one way and not when written the other (ADR-0031: one reading).
- The owner asked on 2026-12-12: should `otherwise` be forced, so that this never happens?

## Options considered
1. **`otherwise` at the end of every set of clauses and of alternatives.** Simple to check. But on a type with constructors (`Maybe`, `Bool`, a declared type, a union), the constructors already cover every value, and an `otherwise` there is never taken. Worse: a constructor added to the type later falls into the `otherwise` without a word. The build should instead name every place that must say what to do with the new constructor (the error unions of ADR-0039 grow by adding members).
2. **Keep the stop at run time, and name the function that holds the alternatives.** This fixes the message (A153), not the cause: a program that builds can still stop.
3. **A warning.** A build that passes with a warning still gives a program that can stop at run time.
4. **The clauses and the alternatives cover every value, and the build checks it.** Chosen.

## Decision
1. **Where.** The rule applies to every place that matches a value against patterns: the clauses of a function or an operator (`fn ::`, `op ::`) and the alternatives on a value (`v ->`, `(| … )`).
   - A lambda takes no constructor pattern in its parameters. Checked on 2026-12-12: `xs map ((Some x) => x + 1)` does not build. So a lambda is not a place of this rule. A lambda that chooses is written with alternatives.
   - Guards keep their own rule (FR-COMP-038, Guards 5).
2. **What covers.**
   - A name, `_` in a clause, and `otherwise` cover every value.
   - For a type with constructors, every constructor must appear, each with its fields covered in turn. These types are a declared sum type, a record (one constructor), `Bool`, `Maybe`, `Result`, and a named union of FR-COMP-045 (its constructors are those of its members and its own).
   - A list is covered by `[]` together with `(x:rest)`, where `x` and `rest` are covered.
   - A tuple is covered when every combination of its elements is covered. The patterns are read as the rows of a matrix: the algorithm of usefulness of L. Maranget, "Warnings for pattern matching", Journal of Functional Programming 17(3), 2007.
   - A literal (`Int`, `Real`, `String`, `Char`) covers its own value only. A type of literals is covered only by a pattern that covers every value.
   - An alternative with a condition (`| p and c =>`) covers nothing, since the condition may be false. The build does not read conditions, as for guards.
   - A clause with guards covers what its patterns cover: its guards end with `otherwise` (FR-COMP-038, Guards 5).
3. **The error.** Clauses or alternatives that leave a value uncovered stop the build. The error:
   - is held by the function that holds them, at the place of the clauses or of the alternatives (ADR-0035);
   - names one value that is not covered, written as a pattern (`Nothing`, `(False, False)`, `(_:_:_)`, an `Int` other than `1` and `2`);
   - says the two ways to write it: a clause or an alternative for that value, or one that covers every value.
4. **The types decide.** The check runs on the checked program: the type of the matched value gives its constructors (ADR-0009, ADR-0029). A value of a type parameter (`A`) has no constructors, so only a pattern that covers every value covers it.
5. **What is left at run time.** A program that builds cannot hold a value that no clause takes. The run-time check of FR-COMP-017 stays as a check of the compiler. If it is ever reached, it is an internal error, said as one, and it names the function of the program: the holder of the alternatives, as A65 does for the type errors.
6. **Not included.** Clauses that are never taken (an alternative after others that already take all its values), beyond what FR-COMP-038 already refuses (a line after `otherwise`). Superseded by ADR-0044 (2026-12-12): a clause or an alternative that no value reaches stops the build.

## Consequences
- A function or alternatives that do not cover every value stop building. The program then writes one of these:
  - the missing case;
  - a clause or an alternative that covers every value;
  - a result type that says there may be no result (`Maybe`).

  For example, "the first element of a list" either takes `[]` or gives `Maybe`. This is a breaking change. The note of the version that builds it says so and gives the forms to write.
- The cases listed in `affects` read the run-time error. They become cases of the build error.
- The compiler, `stable` and the libraries of `.stable/deps` must pass the check before the version is installed. The check itself counts what it refuses. Not counted on 2026-12-12.
- FINDINGS A153 is closed by this decision. A program can no longer reach that message, and the internal error names the function of the program.
- Requirement: FR-COMP-046, status approved.
- Implementation: built in 1.1.56 (FR-COMP-046 "Implementation": cover.ridgun, `cover errs` in the
  checker, `no match msg` in the lowering). The cases of `affects` are the build-error cases of
  TS-COMP-046: `functions/clauses_that_leave_a_value_do_not_build`,
  `alternatives/alternatives_that_leave_a_value_do_not_build`,
  `adts/a_member_no_clause_takes_does_not_build`; the last alternatives of
  `alternatives/guards_under_an_alternative_end_with_otherwise` moved to
  `alternatives/an_alternative_with_a_condition_covers_nothing`; `syntax/a_keyword_is_no_local_name` and
  `functions/a_signature_without_a_clause_does_not_build` keep their own error and gain none.
