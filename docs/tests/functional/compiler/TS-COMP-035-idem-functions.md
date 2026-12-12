---
id: TS-COMP-035
title: An `idem ::` function runs its body once for each different arguments, also across threads; its errors stop the build or the program
level: functional
covers: [FR-COMP-035]
status: automated
automated_in:
  - tests/cases/removed/with_agent_is_said_at_its_place.ridgun
  - tests/cases/functions/idem_does_not_take_a_function.ridgun
  - tests/cases/functions/idem_that_calls_itself_with_the_same_arguments_stops.ridgun
  - tests/cases/functions/idem_with_arguments_runs_once_for_each.ridgun
  - tests/cases/functions/idem_without_arguments_runs_once.ridgun
  - tests/cases/parallel/idem_runs_once_across_threads.ridgun
  - tests/cases/removed/agent_declaration_fails.ridgun
  - tests/cases/removed/with_agent_fails.ridgun
  - tests/cases/strict/arch_and_idem_functions_pass_strict_mode.ridgun
  - tests/toolchain/so_refuses_arch_and_idem_errors.sh
---
# TS-COMP-035 — `idem ::` functions

## Preconditions / fixtures
- The compiler under test: `bin/ridgunc` (or `RIDGUNC=<path>`).
- Run the cases with `sh tests/run-groups.sh functions parallel`. Each case is built and run with the LLVM back end and with the pure x86-64 encoder.
- `FLAGS=--wasm sh tests/run-groups.sh functions parallel` runs the same cases on WebAssembly.
- `idem_runs_once_across_threads.ridgun` needs a system with threads for its promise to mean something; on WebAssembly the program has one thread.

## Steps / inputs
| Test file | What it checks |
|---|---|
| `tests/cases/functions/idem_without_arguments_runs_once.ridgun` | A function without arguments that prints and gives a list prints once for two calls. A function that gives a sink agent gives the same agent to every caller: three messages sent through two paths are in the state of one agent after `agent flush`. |
| `tests/cases/functions/idem_with_arguments_runs_once_for_each.ridgun` | A function of a text prints once for `"ana"` called twice and once more for `"luis"`. A function of a record, a list and a tuple runs again only when one of them differs. `binomial 60 30` ends and gives `118264581564861424`. |
| `tests/cases/parallel/idem_runs_once_across_threads.ridgun` | Six calls from parallel workers with two different arguments run the body twice. Every call gets the right result. |
| `tests/cases/functions/idem_that_calls_itself_with_the_same_arguments_stops.ridgun` | A function that calls itself with the arguments it is computing stops the program with the message of point 5 and exit status 1. |
| `tests/cases/functions/idem_does_not_take_a_function.ridgun` | A parameter that cannot be compared by value stops the build. The message says `cannot be compared by value`. |
| `tests/cases/functions/idem_a_parameter_that_cannot_be_compared_is_said_at_its_declaration.ridgun` | The check of the parameters is said at the declaration of the function and in its name (1.1.48, FINDINGS A146). |
| `removed/with_agent_is_said_at_its_place` | errors, context | `with agent x = y do` is a syntax error at the place of `with`, with the function that writes it (ADR-0042 point 2) |

## Expected results (map to acceptance criteria)
- FR-COMP-035 AC-1 → partly: `idem_without_arguments_runs_once.ridgun` proves "prints once" and "the same agent to every caller". The case calls `agent flush` before it reads the state, so "its messages are handled when `main` ends" is not proven by an automated test of this TS.
- FR-COMP-035 AC-2 → `idem_with_arguments_runs_once_for_each.ridgun`.
- FR-COMP-035 AC-3 → `idem_with_arguments_runs_once_for_each.ridgun` (the first line of the output).
- FR-COMP-035 AC-4 → `idem_runs_once_across_threads.ridgun`.
- FR-COMP-035 AC-5 → `idem_that_calls_itself_with_the_same_arguments_stops.ridgun`.
- FR-COMP-035 AC-6 → `idem_does_not_take_a_function.ridgun` (a parameter of a function type), `tests/cases/removed/agent_declaration_fails.ridgun` (`'agent ::' was removed in 1.0.54`) and `tests/cases/removed/with_agent_fails.ridgun` (`'with agent x = y do' was removed in 1.0.54`).
- beyond the criteria → point 7 of the Statement (every target gives the same results) has no criterion; the five cases prove it when the two groups are run on the three targets.

## Not covered here (to avoid duplication)
- see TS-COMP-009 for agents, sink agents and messages (FR-COMP-009).
- see TS-COMP-034 for `arch ::`, the other declaration word added with `idem ::`.
- `ridgunc check` and `ridgunc build --so` stop on the same `idem ::` errors as the build (`docs/compiler/FINDINGS.md` A10): `tests/toolchain/so_refuses_arch_and_idem_errors.sh`, which carries the marker of this TS, and `tests/runtime/run-cli.sh`, which carries the marker of TS-COMP-034 only.
- The limits of FR-COMP-035 (no bound on the number of results, tensors as arguments, results not copied) are not tested.

## Tests that got the marker on 2026-11-25
These files proved a criterion of this TS, or a point of its requirement, and carried no marker. They carry `@tests TS-COMP-035` now and are in `automated_in`. What each one proves, as it was written when the list was made:

- `tests/cases/removed/agent_declaration_fails.ridgun` → FR-COMP-035 AC-6 (`agent ::` stops the build; the message names `idem ::`).
- `tests/cases/removed/with_agent_fails.ridgun` → FR-COMP-035 AC-6 (`with agent x = y do` stops the build).
- `tests/cases/strict/arch_and_idem_functions_pass_strict_mode.ridgun` → beyond the criteria: `--strict` reads an `idem ::` declaration as the build does. The same file names FR-COMP-034 and is also listed in TS-COMP-034.
