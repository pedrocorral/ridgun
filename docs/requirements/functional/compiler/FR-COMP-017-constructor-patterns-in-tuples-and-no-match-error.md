---
id: FR-COMP-017
title: Constructor Patterns inside Tuples and a Runtime Error when No Clause Matches (RG-114)
type: functional
domain: compiler
status: implemented
priority: must
created: 2026-11-07
updated: 2026-12-12
depends_on:
  - FR-COMP-005
verified_by: [TS-COMP-017]
---
# FR-COMP-017 — Constructor Patterns inside Tuples and a Runtime Error when No Clause Matches (RG-114)

## Statement
1. **Constructors inside tuple and cons patterns.** A constructor pattern, with or without arguments, SHALL match in any element of a tuple pattern and as the head of a cons pattern: `(End _, _)`, `(Ask n, _)`, `(k, Ask n)`, `(Ask a, Ask b)`, `(Ask n : rest)`. Each element is the constructor applied to the sub-patterns written up to the next `,`, `:` or `)`.
2. **No matching clause.** When a call matches none of a function's clauses (every pattern fails, or the guards of the last clause are all false and it has no `otherwise`), the program SHALL stop: it writes `runtime error: no clause of function '<name>' matches its arguments` to standard error and exits with status 1. It SHALL NOT return the zero value of the result type. From the version that builds FR-COMP-046 (ADR-0040, decided 2026-12-12), a program in which a value can reach no clause does not build; this stop is then a check of the compiler, said as an internal error that names the function of the program.

## Rationale
Before 0.9.34 the parser read `(End _, _)` as `End` with three arguments and left the arguments of a constructor in a later tuple element unparsed, so such patterns never matched. The call then fell through every clause and silently returned `0` (an empty `Conn`, HTTP status 0, in edtech). Solstice register RG-114.

## Acceptance Criteria
1. **AC-1**: The RG-114 reproduction prints `PAT picked end 1`; `(Ask n, _)`, `(k, Ask n)`, `(Ask a, Ask b)`, `(Stop, k)` and `(Ask n : _)` match as written (`tests/cases/adts/rg114_constructor_in_tuple_pattern.ridgun`).
2. **AC-2**: Since 1.1.56 (ADR-0040, FR-COMP-046 AC-1) clauses with no pattern for a value do not build (`tests/cases/functions/clauses_that_leave_a_value_do_not_build.ridgun`); up to 1.1.55 a call with no matching pattern printed the lines before it and exited with status 1. A guard block without `otherwise` does not build since 1.1.0 (FR-COMP-038 Guards 5; `tests/cases/guards/rg114_guards_without_otherwise_do_not_build.ridgun`); before, a call where no guard held stopped the same way.
