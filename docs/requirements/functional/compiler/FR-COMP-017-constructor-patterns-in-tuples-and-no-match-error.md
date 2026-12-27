---
id: FR-COMP-017
title: Constructor Patterns inside Tuples and a Runtime Error when No Clause Matches (RG-114)
type: functional
domain: compiler
status: implemented
priority: must
created: 2026-11-07
updated: 2026-12-27
depends_on:
  - FR-COMP-005
verified_by: [TS-COMP-017]
---
# FR-COMP-017 — Constructor Patterns inside Tuples; No Clause Matches (RG-114)

Until 2026-12-13 this text mixed the rule with what earlier versions did. The earlier behaviour is
now in "History" (ADR-0048).

## Statement
1. **Constructors inside tuple and cons patterns.** A constructor pattern, with or without
   arguments, matches in any element of a tuple pattern and as the head of a cons pattern:
   `(End _, _)`, `(Ask n, _)`, `(k, Ask n)`, `(Ask a, Ask b)`, `(Ask n : rest)`. Each element is
   the constructor applied to the sub-patterns written up to the next `,`, `:` or `)`. The
   constructor is written first: `(1 Ask)` is no pattern (FR-COMP-014 point 1, 2026-12-27).
2. **No matching clause.** A program in which a value can reach no clause of a function does not
   build (FR-COMP-046; ADR-0040, decided 2026-12-12). The rule for a call that matches none of a
   function's clauses (every pattern fails, or the guards of the last clause are all false and it
   has no `otherwise`) stays under it, as a check of the compiler:
   - the program stops: it writes an error to standard error and exits with status 1;
   - it never returns the zero value of the result type;
   - the error is said as an internal error that names the function of the program. It starts
     `internal error of the compiler: no clause of '<name>' took the value it was given`.

## Rationale
Before 0.9.34 the compiler read `(End _, _)` as `End` with three arguments, and left the arguments
of a constructor in a later tuple element unread. So such patterns never matched. The call then
fell through every clause and gave `0` without a word (an empty `Conn`, HTTP status 0, in edtech).
Solstice register RG-114.

## Acceptance Criteria
1. **AC-1**: The RG-114 reproduction prints `PAT picked end 1`; `(Ask n, _)`, `(k, Ask n)`,
   `(Ask a, Ask b)`, `(Stop, k)` and `(Ask n : _)` match as written
   (`tests/cases/adts/rg114_constructor_in_tuple_pattern.ridgun`).
2. **AC-2**: Clauses with no pattern for a value do not build (ADR-0040, FR-COMP-046 AC-1;
   `tests/cases/functions/clauses_that_leave_a_value_do_not_build.ridgun`). A guard block without
   `otherwise` does not build (FR-COMP-038 Guards 5;
   `tests/cases/guards/rg114_guards_without_otherwise_do_not_build.ridgun`).

## History
- 0.9.34 (Solstice register RG-114): this requirement. A call that matched no clause stopped the
  program with `runtime error: no clause of function '<name>' matches its arguments` on standard
  error and status 1.
- 1.1.0 (FR-COMP-038 Guards 5): a guard block without `otherwise` does not build. Before, a call
  where no guard held stopped the program the same way.
- 1.1.56 (ADR-0040, FR-COMP-046 AC-1): clauses with no pattern for a value do not build. Up to
  1.1.55 a call with no matching pattern printed the lines before it and exited with status 1.
  From this version the stop of point 2 is a check of the compiler, said as an internal error.
- 2026-12-13 (ADR-0048): restated as behaviour; history moved here.
