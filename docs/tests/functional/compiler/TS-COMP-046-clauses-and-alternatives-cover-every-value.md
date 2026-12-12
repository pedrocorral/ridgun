---
id: TS-COMP-046
title: The clauses of a function and the alternatives on a value cover every value; the build checks it
level: functional
covers: [FR-COMP-046]
status: automated
automated_in:
  - tests/cases/functions/clauses_that_leave_a_value_do_not_build.ridgun
  - tests/cases/alternatives/alternatives_that_leave_a_value_do_not_build.ridgun
  - tests/cases/adts/a_member_no_clause_takes_does_not_build.ridgun
  - tests/cases/lists/a_list_without_a_clause_for_two_elements_does_not_build.ridgun
  - tests/cases/alternatives/a_tuple_of_two_bools_is_covered_by_every_combination.ridgun
  - tests/cases/alternatives/an_alternative_with_a_condition_covers_nothing.ridgun
  - tests/cases/adts/clauses_that_take_every_constructor_build_without_otherwise.ridgun
  - tests/cases/functions/a_clause_that_cannot_be_read_adds_no_coverage_error.ridgun
  - tests/cases/adts/a_constructor_no_type_declares_adds_no_coverage_error.ridgun
  - tests/cases/adts/a_type_named_like_a_builtin_one_is_read_by_its_constructors.ridgun
  - tests/cases/opaque/a_refused_expand_adds_no_coverage_error.ridgun
  - tests/cases/functions/a_clause_after_those_that_take_its_values_does_not_build.ridgun
  - tests/cases/alternatives/an_alternative_after_those_that_take_its_values_does_not_build.ridgun
  - tests/cases/functions/a_clause_after_guards_or_a_condition_is_reached.ridgun
  - tests/cases/tensors/a_function_on_tensors_of_any_rank_that_takes_one_rank_does_not_build.ridgun
  - tests/cases/tensors/a_tensor_clause_after_one_of_its_rank_does_not_build.ridgun
  - tests/cases/tensors/tensor_patterns_choose_by_rank.ridgun
---
# TS-COMP-046 — Clauses and alternatives cover every value

## Preconditions / fixtures
- `bin/ridgunc`; run with `./bin/ridgunc run tests/run.ridgun <group>` (each case on LLVM and on the
  pure x86-64 encoder); a case of a build error checks the message.

## Steps / inputs
Each case is one program with its expected output or its build error.

## Expected results (map to acceptance criteria)
- AC-1 → `functions/clauses_that_leave_a_value_do_not_build` (errors: the function, the place of its
  declaration, the value `0`, the two ways to write it); the third clause that takes every value builds
  → `adts/clauses_that_take_every_constructor_build_without_otherwise` (`word`).
- AC-2 → `alternatives/alternatives_that_leave_a_value_do_not_build` (errors: held by `main`, not
  `__rg_lambda_0`, at the place of the constructor written, the value `(Some _)`); with `Nothing` and
  `Some` they build with no `otherwise` → `clauses_that_take_every_constructor_build_without_otherwise`
  (`kind`).
- AC-3, AC-7 → `adts/a_member_no_clause_takes_does_not_build` (errors: a union through its members,
  the value `(NotFound _)`).
- AC-4 → `lists/a_list_without_a_clause_for_two_elements_does_not_build` (errors: `(_:_:_)`; `[]`
  with `(x:rest)` builds in the same program).
- AC-5 → `alternatives/a_tuple_of_two_bools_is_covered_by_every_combination` (errors:
  `(False, False)`).
- AC-6 → `alternatives/an_alternative_with_a_condition_covers_nothing` (errors: the conditions are not
  read).
- Point 2 as a whole → `clauses_that_take_every_constructor_build_without_otherwise` (result,
  neighbours: every constructor of a declared type with its fields in turn, `Bool`, `Maybe`, lists,
  every combination of a tuple, a union, a name after literals, guards that end with `otherwise`, an
  alternative with a condition followed by one without).
- AC-8 → the compiler, `stable` and the prelude build with the check (the fixed point of the version
  that builds it); the cases of ADR-0040 `affects` are the cases of AC-1, AC-2, AC-3 and AC-6.
- A function with another error is not checked ("Implementation") →
  `functions/a_clause_that_cannot_be_read_adds_no_coverage_error` (errors: a syntax error, the message
  ends with it) and `adts/a_constructor_no_type_declares_adds_no_coverage_error` (errors, context: an
  error of the checker held by the function, the message ends with it); a declaration refused waits
  the whole check → `opaque/a_refused_expand_adds_no_coverage_error` (errors, neighbours: the
  constructor of the refused `expand type` is not said as missing).
- The type of a column by its constructors ("Implementation") →
  `adts/a_type_named_like_a_builtin_one_is_read_by_its_constructors` (result: the error names `NoBox`
  of the program's `Maybe`) and `names/a_type_of_a_module_named_like_a_builtin_type` (neighbours:
  the built-in `Maybe` and the program's in one body build).
- AC-9 (point 5, 1.1.63, ADR-0044) → `functions/a_clause_after_those_that_take_its_values_does_not_build`
  (errors: held by `kname`, the patterns `KC n` as written, the two ways out),
  `alternatives/an_alternative_after_those_that_take_its_values_does_not_build` (errors: at the place of
  the first constructor, `(True, True)`, without the captured names) and
  `functions/a_clause_after_guards_or_a_condition_is_reached` (neighbours, result, targets: an alternative
  after one with the same pattern and a condition, a constructor after the constructors before it, a
  literal after other literals, and a sequence binding are reached and run).
- AC-10 (tensor patterns by rank, 1.1.63, FINDINGS A175) →
  `tensors/a_function_on_tensors_of_any_rank_that_takes_one_rank_does_not_build` (errors: the value
  `(Tensor[_ * _ * _] _)`, the first rank no clause takes), `tensors/a_tensor_clause_after_one_of_its_rank_does_not_build`
  (errors, neighbours: a dimension written as a number after the pattern of its rank; the clause of
  rank 2 before it does not hide it) and `tensors/tensor_patterns_choose_by_rank` (result, neighbours,
  targets: ranks 1, 2 and 3 chosen by their clauses, a number before the pattern of its rank, a type
  that writes its rank needs one clause).
- Not covered by a case: a pattern `(Tensor[U8 ^ k] t)` beside patterns that write a rank (it takes
  every tensor, as a name; the same row of `_`).
- Not covered by a case: a function of a library in `.stable/deps` that leaves a value (the same check;
  `stable` reads it when it builds).
- Point 4 (the run-time stop as an internal error that names the function of the program): not
  reachable by a program that builds; read in `no match msg` (compiler.ridgun). Not covered by a case.
