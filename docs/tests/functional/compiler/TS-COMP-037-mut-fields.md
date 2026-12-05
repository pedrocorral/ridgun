---
id: TS-COMP-037
title: A mut field is written in place by its module, and no mutable value reaches another thread
level: functional
covers: [FR-COMP-037]
status: automated
automated_in:
  - tests/cases/mutfields/a_mut_field_is_written_in_place_and_every_name_sees_it.ridgun
  - tests/cases/mutfields/a_field_that_is_not_mut_cannot_be_written.ridgun
  - tests/cases/mutfields/a_mut_field_is_written_only_by_its_module.ridgun
  - tests/cases/mutfields/a_variable_named_like_a_module_writes_its_field.ridgun
  - tests/cases/mutfields/a_text_field_written_a_million_times_keeps_its_memory.ridgun
  - tests/cases/mutfields/parallel_map_refuses_a_function_that_takes_a_mut_record.ridgun
  - tests/cases/mutfields/parallel_map_refuses_a_closure_that_captured_a_mut_record.ridgun
  - tests/cases/mutfields/a_closure_kept_in_a_variable_is_still_refused.ridgun
  - tests/cases/mutfields/a_closure_given_to_a_function_that_runs_it_on_threads_is_refused.ridgun
  - tests/cases/mutfields/a_parallel_branch_refuses_a_list_of_mut_records.ridgun
  - tests/cases/mutfields/an_agent_cannot_get_a_mut_record.ridgun
  - tests/cases/mutfields/a_message_cannot_hold_a_mut_record.ridgun
  - tests/cases/mutfields/an_idem_function_cannot_give_a_mut_record.ridgun
  - tests/cases/mutfields/parallel_forms_without_mut_values_still_run.ridgun
  - tests/cases/mutfields/a_generic_function_with_a_mut_record_is_refused_on_threads.ridgun
---
# TS-COMP-037 — mut fields

## How to run
- `sh tests/run-groups.sh mutfields`: each case is built with the LLVM back end and with the pure x86-64 encoder.
- `FLAGS=--wasm sh tests/run-groups.sh mutfields`: the same cases for WebAssembly.

## Cases
| Case | Criterion | What it checks |
|---|---|---|
| `a_mut_field_is_written_in_place_and_every_name_sees_it` | AC 1, 2 | the write is seen through another name; a text field; `with` gives a separate record |
| `a_field_that_is_not_mut_cannot_be_written` | AC 3 | the error for a field without `mut` |
| `a_mut_field_is_written_only_by_its_module` | AC 4 | the error for a write from another module |
| `a_variable_named_like_a_module_writes_its_field` | AC 5 | `counter.total = 0` with a variable and a module both named `counter` |
| `a_text_field_written_a_million_times_keeps_its_memory` | AC 6 | under 20 MB, and the live blocks at the end are those at the start |
| `parallel_map_refuses_a_function_that_takes_a_mut_record` | AC 7 | a function and a list of mutable type |
| `parallel_map_refuses_a_closure_that_captured_a_mut_record` | AC 7 | a capture |
| `a_closure_kept_in_a_variable_is_still_refused` | AC 7 | a capture behind a name |
| `a_closure_given_to_a_function_that_runs_it_on_threads_is_refused` | AC 7 | a parameter that reaches `||map` |
| `a_parallel_branch_refuses_a_list_of_mut_records` | AC 8 | a `||` branch, a mutable type inside a list |
| `parallel_forms_without_mut_values_still_run` | AC 9, 12 | `||map`, a `||` branch, a generic function with `Int`, a parameter passed to `||map`, and a sequential `map` with a capture |
| `an_agent_cannot_get_a_mut_record` | AC 10 | the state of an agent |
| `a_message_cannot_hold_a_mut_record` | AC 10 | `send` |
| `an_idem_function_cannot_give_a_mut_record` | AC 11 | `idem ::` |
| `a_generic_function_with_a_mut_record_is_refused_on_threads` | AC 12 | the same generic function with a mutable type |

## Not covered
- `ask`, `send … through` and `agent sink` with a mutable value: they go through the same check as `send` and `agent`, but have no case of their own.
- A closure taken out of a list or a record and given to `||map`: the name that holds the list is marked, but no case builds that program.
- Programs of several modules with the thread rule: the cases of threads have one module.
