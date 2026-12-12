---
id: TS-COMP-017
title: A constructor pattern matches inside a tuple or cons pattern; a call that matches no clause stops the program
level: functional
covers: [FR-COMP-017]
status: automated
automated_in:
  - tests/cases/adts/rg114_constructor_in_tuple_pattern.ridgun
  - tests/cases/functions/clauses_that_leave_a_value_do_not_build.ridgun
  - tests/cases/guards/rg114_guards_without_otherwise_do_not_build.ridgun
---
# TS-COMP-017 — Constructor patterns inside tuples, and the runtime error when no clause matches

## Preconditions / fixtures
- The compiler `bin/ridgunc` (or the one named by `RIDGUNC`).
- The LLVM tools for the LLVM path. The runner builds each case for LLVM and for the pure x86-64 encoder.
- Run: `sh tests/run-groups.sh adts functions guards`. For WebAssembly: `FLAGS=--wasm sh tests/run-groups.sh adts functions guards`.

## Steps / inputs
| Test file | What it checks |
|---|---|
| `tests/cases/adts/rg114_constructor_in_tuple_pattern.ridgun` | A constructor, with or without arguments, matches as an element of a tuple pattern and as the head of a cons pattern. The first line of output is `PAT picked end 1`. |
| `tests/cases/functions/clauses_that_leave_a_value_do_not_build.ridgun` | Since 1.1.56 (ADR-0040) clauses that leave a value do not build: the error names the function and the value `0`. Up to 1.1.55 the case was `rg114_no_clause_matches_exits_with_error`: the call printed the lines before it, then `runtime error: no clause of function 'only_one' matches its arguments`, and exited with status 1. |
| `tests/cases/guards/rg114_guards_without_otherwise_do_not_build.ridgun` | Guards of the last clause without `otherwise` do not build (FR-COMP-038 Guards 5, 1.1.0); up to 1.1.0 the call stopped with a runtime error and exit status 1 when no guard held. |

## Expected results (map to acceptance criteria)
- FR-COMP-017 AC-1 → `rg114_constructor_in_tuple_pattern.ridgun`
- FR-COMP-017 AC-2 → `clauses_that_leave_a_value_do_not_build.ridgun` (no pattern for a value: a build error since 1.1.56), `rg114_guards_without_otherwise_do_not_build.ridgun` (a guard block without `otherwise` is refused by the build since 1.1.0)

## Not covered here (to avoid duplication)
- Algebraic data types and pattern matching in general (FR-COMP-005): not here. `rg114_constructor_in_tuple_pattern.ridgun` names FR-COMP-005 as a source, but this TS does not claim a criterion of FR-COMP-005. TS-COMP-005 and TS-COMP-007 hold the tests of names that carry a marker and name FR-COMP-005; the other tests that name FR-COMP-005 have no marker yet.
- The runtime error for a tensor index out of range, which follows the same rule (stderr, exit status 1): see TS-COMP-020.

## Tests without a marker that belong here
none
