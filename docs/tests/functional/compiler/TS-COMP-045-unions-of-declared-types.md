---
id: TS-COMP-045
title: Unions of declared types; receive from timeout gives Result T ReplyErr
level: functional
covers: [FR-COMP-045]
status: automated
automated_in:
  - tests/cases/adts/a_value_that_may_be_absent_changed_in_a_round_and_in_lines_is_read_only_where_it_is_there.ridgun
  - tests/cases/adts/a_value_that_may_be_absent_is_read_only_where_it_is_there.ridgun
  - tests/cases/adts/
  - tests/cases/mutfields/ (the two cases of unions)
  - tests/cases/agents/receive_from_timeout_gives_a_result_of_reply_err.ridgun
  - tests/runtime/run-build-time.sh
  - tests/cases/adts/a_constructor_of_no_parts_after_a_value_is_an_operand_beside_one_of_another_type_with_parts.ridgun
  - tests/cases/adts/a_constructor_of_parts_with_its_type_after_a_value_does_not_build.ridgun
  - tests/cases/adts/a_constructor_written_with_its_module_and_its_type_is_of_that_type.ridgun
  - tests/cases/adts/a_constructor_written_with_its_type_is_a_function_and_may_be_of_a_type_with_parameters.ridgun
  - tests/cases/adts/a_constructor_written_with_its_type_is_of_that_type_wherever_it_stands.ridgun
  - tests/cases/adts/a_name_after_a_type_that_is_no_constructor_of_it_is_said_at_the_name.ridgun
  - tests/cases/adts/a_type_before_a_constructor_is_the_one_the_file_reads_as_a_type.ridgun
  - tests/cases/adts/a_type_before_a_constructor_that_two_modules_have_is_said.ridgun
---
# TS-COMP-045 — Unions of declared types

## Preconditions / fixtures
- `bin/ridgunc`; run with `./bin/ridgunc run tests/run.ridgun adts` (each case on LLVM and on the pure
  x86-64 encoder); the gate runs them also as a dependency of a project.

## Steps / inputs
Each case is one program with its expected output, exit status or build error.

## Expected results (map to acceptance criteria)
- AC-1 → `a_union_holds_the_values_of_its_member_types` (result, targets).
- AC-2 → `a_result_of_a_member_holds_where_a_result_of_its_union_is_expected` (result).
- AC-3 → `alternatives_of_two_member_types_without_a_declared_type_do_not_build` (errors).
- AC-4 → `agents/receive_from_timeout_gives_a_result_of_reply_err` (result, targets); the printed values
  of `agents/receive_from_timeout_gives_ok_or_err_timeout` stay as they were.
- AC-5 → `a_member_with_type_parameters_does_not_build` (the place of the union),
  `a_union_that_holds_itself_does_not_build`, `a_union_with_type_parameters_does_not_build` (errors).
- AC-6 → `a_module_with_its_own_ok_writes_the_built_in_one_with_its_type` (neighbours, result).
- AC-7 → `a_member_no_clause_takes_does_not_build` (errors: since 1.1.56 the build stops and names
  `(NotFound _)`, ADR-0040, TS-COMP-046; up to 1.1.55 the case read exit status 1 and the message of
  FR-COMP-017).
- AC-8 → `two_constructors_of_one_name_in_a_union_do_not_build`,
  `a_program_timeout_with_a_field_hides_the_built_in_timeout` (neighbours).
- Point 1, the scope: `a_member_is_read_in_the_scope_of_its_union` (context: a member of an imported
  module; a value of a union to an agent and back; `expand type` adds a member);
  `a_type_whose_constructor_has_its_name_builds` (FINDINGS A143).
- Point 5, a cause two members reach: `a_cause_two_members_reach_is_one_constructor` (result, context,
  targets), and e153 to e155 of "test types and checks" (errors); a member no test tells is refused at the
  union, e152 (FINDINGS E678).
- Point 3, one way only: `a_union_value_does_not_hold_where_a_member_is_expected`,
  `a_result_of_a_union_does_not_hold_where_a_result_of_a_member_is_expected` (errors).
- Speed and memory → tests/runtime/run-build-time.sh, block "Unions of declared types": 800 unions
  of two levels are checked in at most 1.5 times (+300 ms) the check of the same functions over sum
  types, with at most 64 MB more peak memory, and both programs print `800 1 3`.

- A record as a member: `a_record_is_a_member_of_a_union` (result, context).
- A member with a `mut` field: `mutfields/a_union_whose_member_holds_a_mut_field_stays_on_its_thread`
  (errors) and `mutfields/a_tensor_filled_from_a_union_value_copies_its_mut_member` (result: the copy
  by the constructors of the member, `member variants`).

## Not covered
- WebAssembly: the cases run on LLVM and on the pure x86-64 encoder; a union has nothing of its own to
  lower (a value keeps the constructor of its member), so the wasm32 back end gets the same native IR.

## The causes of a reply that does not come (2026-12-22)
- `adts/a_program_stopped_with_a_field_hides_the_built_in_stopped` → AC-8: the built-in is written `Stopped.Stopped` (neighbours).
- `agents/no_type_chan_err_in_a_signature` → AC-9: `ChanErr` is no type (errors).
- `adts/a_member_no_clause_takes_does_not_build`, `adts/a_union_holds_the_values_of_its_member_types` and the other cases of `AppErr` take `Stopped` beside `Timeout`.
