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
  - tests/cases/adts/a_name_in_parentheses_inside_a_pattern_is_that_name.ridgun
  - tests/cases/adts/a_name_in_parentheses_inside_an_alternative_is_that_name.ridgun
  - tests/cases/adts/a_constructor_before_its_parts_is_read_wherever_it_stands.ridgun
  - tests/cases/adts/a_value_built_with_its_constructor_after_a_part_does_not_build.ridgun
  - tests/cases/adts/a_constructor_written_after_the_name_a_pipe_gave_its_value_to_does_not_build.ridgun
  - tests/cases/adts/a_constructor_written_after_a_local_function_does_not_build.ridgun
  - tests/cases/adts/a_constructor_written_after_its_part_in_a_pattern_does_not_build.ridgun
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

- A name in parentheses inside a pattern (1.1.62, FINDINGS A169) → `a_name_in_parentheses_inside_a_pattern_is_that_name` (result, neighbours, targets: `(rest)` inside a constructor and the tail of a cons pattern is that name; a clause whose whole list is `(s)` binds its arguments as one sequence, for a function named with several words too); `a_name_in_parentheses_inside_an_alternative_is_that_name` (context, result: inside an alternative, on a constructor of another module, inside a tuple; a sequence binding read by the template of a name of several words and by a name of one word). Not covered: a tensor pattern in parentheses.
- A constructor stands before its parts (FR-COMP-014 AC-5; the owner, 2026-12-27; FINDINGS E1037) → `a_constructor_before_its_parts_is_read_wherever_it_stands` (result, neighbours: matched as a parameter, in a tuple, at the head of a list, inside another constructor and in alternatives; built in a call; given its first part by a pipe; a function, a field and `map` after a value as before); `a_constructor_written_after_its_part_in_a_pattern_does_not_build` and `a_value_built_with_its_constructor_after_a_part_does_not_build` (errors: refused where it stands); `a_constructor_written_after_the_name_a_pipe_gave_its_value_to_does_not_build` and `a_constructor_written_after_a_local_function_does_not_build` (errors, neighbours: `x -> low Has` and `k Has` are refused, never read as something else)

## Not covered here (to avoid duplication)
- Algebraic data types and pattern matching in general (FR-COMP-005): not here. `rg114_constructor_in_tuple_pattern.ridgun` names FR-COMP-005 as a source, but this TS does not claim a criterion of FR-COMP-005. TS-COMP-005 and TS-COMP-007 hold the tests of names that carry a marker and name FR-COMP-005; the other tests that name FR-COMP-005 have no marker yet.
- The runtime error for a tensor index out of range, which follows the same rule (stderr, exit status 1): see TS-COMP-020.

## Tests without a marker that belong here
none
