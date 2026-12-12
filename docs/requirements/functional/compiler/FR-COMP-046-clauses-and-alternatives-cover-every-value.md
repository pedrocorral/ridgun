---
id: FR-COMP-046
title: The clauses of a function and the alternatives on a value cover every value; the build checks it
status: approved
priority: must
created: 2026-12-12
updated: 2026-12-12
depends_on:
  - FR-COMP-017
  - FR-COMP-038
  - FR-COMP-045
related:
  - ADR-0040
  - ADR-0039
  - ADR-0035
  - ADR-0031
verified_by: []
---
# FR-COMP-046 — Clauses and alternatives cover every value

## Statement
1. **Where.** The clauses of a function or an operator (`fn ::`, `op ::`), and the alternatives on a value (`v ->`, `(| … )`), SHALL cover every value of the type they match. Guards keep FR-COMP-038, Guards 5.
2. **What covers.**
   - A name, `_` in a clause, and `otherwise` SHALL cover every value.
   - A type with constructors SHALL be covered when every constructor appears, each with its fields covered. This holds for a declared sum type, a record, `Bool`, `Maybe`, `Result`, and a named union (its constructors are those of its members and its own, FR-COMP-045).
   - A list SHALL be covered by `[]` together with `(x:rest)`, where `x` and `rest` are covered.
   - A tuple SHALL be covered when every combination of its elements is covered.
   - A literal SHALL cover its own value only.
   - A value of a type parameter SHALL be covered only by a pattern that covers every value.
   - An alternative with a condition (`| p and c =>`) SHALL cover nothing.
3. **The error.** Clauses or alternatives that leave a value uncovered SHALL stop the build. The error SHALL:
   - be held by the function that holds them, at their place;
   - name one value that is not covered, written as a pattern;
   - say that a clause or an alternative for it, or one that covers every value, makes the build pass.
4. **Run time.** A program that builds SHALL NOT stop with the run-time error of FR-COMP-017 point 2. If that check is reached, it SHALL be said as an internal error of the compiler, naming the function of the program that holds the clauses or the alternatives.

## Rationale
See ADR-0040. Up to 1.1.52, a value that no clause or alternative takes builds, and the program stops when it runs. For alternatives, the message names `__rg_lambda_0`, a function the program does not have (FINDINGS A153). Forcing `otherwise` everywhere was not chosen. On a type with constructors, it is never taken, and a constructor added later falls into it without a word.

## Acceptance Criteria
- **AC-1:** `fn :: f Int => Int` with the clauses `f 1 = 10` and `f 2 = 20` stops the build. The error names `f`, its place, and an `Int` other than 1 and 2. With a third clause `f n = 0`, it builds.
- **AC-2:** alternatives `m -> | Some n => n` on a `Maybe Int` stop the build and name `Nothing`. With `| Nothing => 0` added, they build, with no `otherwise`.
- **AC-3:** a match over the union `AppErr = FileErr | NotFound` with no clause for `NotFound` stops the build and names `NotFound`. This replaces FR-COMP-045 AC-7.
- **AC-4:** `[]` with `(x:rest)` covers a list. `[]` with `[x]` does not, and the error names a list of two elements or more.
- **AC-5:** the alternatives `| (True, _) =>` and `| (_, True) =>` stop the build and name `(False, False)`.
- **AC-6:** `| n and n > 0 =>` followed by `| n and n <= 0 =>` stops the build: conditions are not read, as for guards.
- **AC-7:** a constructor added to a declared type stops the build at every match that does not take it.
- **AC-8:** the compiler and `stable` build with the check. The cases that read the run-time error (ADR-0040 `affects`) become cases of the build error.

## Implementation
Not started (2026-12-12).
