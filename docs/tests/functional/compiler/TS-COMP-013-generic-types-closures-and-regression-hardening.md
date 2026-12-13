---
id: TS-COMP-013
title: Generic types of the program, lambdas that capture local values, the built-in Option, bounded memory of agents, and the fixes of 0.9.29
level: functional
covers: [FR-COMP-013]
status: automated
automated_in:
  - tests/cases/syntax/a_constructor_pattern_as_a_lambda_parameter_is_said_at_it.ridgun
  - tests/cases/syntax/a_lambda_head_without_parentheses_is_said_whatever_its_parameters.ridgun
  - tests/cases/syntax/after_a_parameter_a_lambda_does_not_take_the_reading_goes_on.ridgun
  - tests/cases/functions/lambdas_of_names_tuples_and_no_parameter_read_as_before.ridgun
  - src/test/ridgun/test core language.ridgun
  - src/test/ridgun/test lib and plugins.ridgun
  - src/test/ridgun/test names.ridgun
  - tests/cases/adts/a_type_with_parameters_is_written_alone_or_with_all_its_arguments.ridgun
  - tests/cases/adts/a_type_written_with_fewer_arguments_than_its_parameters_stops_at_its_declaration.ridgun
  - tests/cases/adts/a_type_written_with_more_arguments_than_its_parameters_stops_at_its_signature.ridgun
  - tests/cases/agents/answers_reach_the_asker_with_send_and_ask_mixed.ridgun
  - tests/cases/agents/no_leak_50k_messages.ridgun
  - tests/runtime/run-build-time.sh
  - tests/runtime/run-lowering-size.sh
  - tests/runtime/run-parse-time.sh
---
# TS-COMP-013 — Generic types, closures and the regression fixes of 0.9.29

## Preconditions / fixtures
- `bin/ridgunc` and `bin/stable`. The two unit suites are programs of `src/test/ridgun/`; `bin/stable test` builds and runs them from the repository root.
- `test core language.ridgun` writes files under `/tmp` and runs `./bin/ridgunc check` on itself, with a bound of 5 000 ms on the machine of the run.
- The three scripts run from the repository root (`sh tests/runtime/run-build-time.sh`, `run-lowering-size.sh`, `run-parse-time.sh`; `RIDGUNC=<path>`). They compare two times of the same run, so they need a machine that is not busy.
- Run the cases with `sh tests/run-groups.sh agents`. `no_leak_50k_messages.ridgun` has a bound of memory (`max-rss-mb: 16`).

## Steps / inputs
| Test file | What it checks |
|---|---|
| `src/test/ridgun/test core language.ridgun` | Section "FR-COMP-013": `type GenericResult T E = GenOk T \| GenErr E` used as `GenericResult Int String` and with a `String` payload; `type GenericBox A`; `type GenericPage T = page_items: [T], page_total: Int` built with a list of texts and with a list of Ints in one function. Lambdas: `(x => x + offset)` given to a function of the program, to `map`; `(x => x >= bonus)` to `filter`; `(acc x => acc + x + bonus)` to `fold`; `(u => prefix + u)` with a captured text; `(=> offset + bonus)`; `((a b) => a + b + offset)` on a list of pairs; a lambda of several lines. Section "v0.9.29": a partial application kept in a variable and given to a function (TL-001); `<`, `>`, `<=`, `>=` on texts (TL-002); a `Channel` in a signature (TL-003); `\|\|map` and `\|\|filter` with a lambda that captures a local (RG-100); `False and (…)` and `True or (…)` do not run their right side (RG-103: the file it would write is not there); a parameter named as a function (WR-002); a function and an operator that start with the same words (WR-003); `write file` makes a file that is not executable and keeps mode `0600` on a second write (WR-005); `ridgunc check` of the suite ends in less than 5 000 ms (WR-004). |
| `src/test/ridgun/test lib and plugins.ridgun` | Section 7: seven programs that do not pass `ridgunc check`, each with its message: `(() => 42)`; `(() => Int)` in a signature; `f = x => x + 1`; `(Int => Int)` as an expression; `(conn => conn)` in a signature; `(a b => a + b)` given to `map` over pairs (`use '((a b) => ...)' to destructure a tuple`); `((acc x) => acc + x)` given to `fold` (`use '(a b => ...)' for multiple parameters`). |
| `tests/cases/agents/no_leak_50k_messages.ridgun` | 50 000 `ask` round trips on one stateless agent of one `Int` give the right sum and stay inside 16 MB. |
| `tests/cases/agents/answers_reach_the_asker_with_send_and_ask_mixed.ridgun` | The program matches `Some r` and `Nothing` on the result of `try receive from` and declares no `Maybe` type. |
| `src/test/ridgun/test names.ridgun` | Unit suite on the map of names of the compiler (`names.ridgun`, a level tree in the order of the texts): 100 000 names put in order and backwards give a level tree of height 24 at most and the same walk; a map kept before a `put` keeps its old value; `put first` of a name the map has gives the same map and no new node; `get`, `has` and `find`. |
| `tests/runtime/run-build-time.sh` | A program of N small functions, with one `idem ::` and one `arch ::` function, built for N = 1 500 and 3 000: the phase "lower to native code" of the second takes at most 3 times the first, and the program prints the right numbers. A program of 6 000 functions built in parts: after a change of one text or one function the build is much shorter than the first, the pure x86-64 and the wasm32 builds work, the build runs inside 5 GB of address space, and a type error in one function stops the build and names it. |
| `tests/runtime/run-lowering-size.sh` | One function with a block of N and 2N statements, and N and 2N record fields: the phase "lower to native code" of the larger program takes at most 3 times the smaller; a block of 800 and 1600 calls that bind names: at most 2.5 times plus 60 ms, and its build under 1 GB of peak resident memory (FINDINGS A144, ADR-0018 note of 1.1.51); a `::` chain of 2000 and 4000 parts: at most 3 times plus 300 ms; a call nested 2000 and 4000 deep: at most 2.5 times plus 100 ms (the moves of OPT-023 count each part once, FINDINGS B38); each program prints the right value. |
| `tests/runtime/run-parse-time.sh` | Four shapes at a size N and 2N (a family of functions that start with the same word; N import lines; N types in 20 modules; long names that differ only in the middle): the phase "parse" of the larger takes at most 3 times the smaller plus 300 ms, and each program prints the right number. A fifth shape, functions that go through the parts of the type checker joined in 1.1.7 (FR-COMP-038 AC 17), is measured on the phase "typecheck and analysis" with the same bound, and on the peak memory of the compiler (at most 3 times plus 100 MB). A sixth shape reaches the functions of N modules through a module that offers them with `export` (1.1.8), and a seventh is N functions whose alternatives end with an alternative that takes every value, followed by an outer alternative (FR-COMP-038 AC 18, 1.1.9): both on the phase "parse" and on the peak memory, with the same bounds. |

## Expected results (map to acceptance criteria)
- Statement point 2, a lambda is known by its `=>` (1.1.55, FINDINGS A154) → `a_constructor_pattern_as_a_lambda_parameter_is_said_at_it` and `after_a_parameter_a_lambda_does_not_take_the_reading_goes_on` (errors, context: the error is at the parameter, for a constructor pattern, a literal, a type name and a list, and the reading goes on after each lambda), `a_lambda_head_without_parentheses_is_said_whatever_its_parameters` (errors: `f = Some x => x + 1` gives the error of the parentheses), `lambdas_of_names_tuples_and_no_parameter_read_as_before` (result, neighbours: tuples with and without a comma, `_`, two parameters, `(=> e)`, alternatives, a tuple and a group of an expression). `test lib and plugins.ridgun` section 7 checks `(Int => Int)` in an expression against the new message; no runner of the gate runs that file.
- FR-COMP-013 AC-1 → `test core language.ridgun` (a generic sum type and a generic record, each with two instances in one program; the names are `GenericResult` and `GenericPage`). An update with `with` on a generic record is not in the suite.
- FR-COMP-013 AC-2 → partly: `test core language.ridgun` proves lambdas that capture an `Int` and a `String` in `map`, `filter`, `fold` and functions of the program. A captured record is not proven. "Without memory leaks" is not proven for lambdas (the suite `test parallel and tensors.ridgun`, no marker of this TS, counts live blocks around partial applications only).
- FR-COMP-013 AC-3 → partly: `no_leak_50k_messages.ridgun` proves 50 000 round trips inside 16 MB, with `Int` messages and a stateless agent of one parameter. Text and record messages, a stateful agent (`S M => S R`) and an agent of two arguments under the same bound are not proven. `answers_reach_the_asker_with_send_and_ask_mixed.ridgun` proves `try receive from` with `Some` / `Nothing` and no `type Maybe` in the program.
- FR-COMP-013 AC-4 → not proven by an automated test of this TS. No test has a file in a folder that imports a file beside it by its bare name (`tests/runtime/run-modules.sh` has imports with a folder, `import web/router`, and a file in a folder that imports a file of the root). `str split` on a long text is a function of the libs repository and has no test here.
- FR-COMP-013 AC-5 → not proven by an automated test of this TS: it asks that the tests exist and pass. `python3 tests/run.py`, which it names, is not the runner any more (`tests/run.ridgun` is).
- beyond the criteria → `test lib and plugins.ridgun` section 7 proves the messages of point 2 of the Statement (parentheses, `(=> expr)`, types against values, several parameters against a tuple). `test core language.ridgun` proves point 6 for TL-001, TL-002, TL-003, RG-100, RG-103, WR-002, WR-003, WR-005, and the speed assertion of point 5 (WR-004).
- beyond the criteria → point 5 of the Statement (the passes of the compiler take time in N log N, not in the square of the program; "verified by an automated compilation-speed assertion") has no criterion. `run-parse-time.sh` holds it for the phase "parse", `run-build-time.sh` and `run-lowering-size.sh` for the phase "lower to native code", each as "twice the program, at most 3 times the time". `test names.ridgun` holds the property the point asks of its trees (balanced; ADR-0018) for the map of names of `names.ridgun`. The checks of `run-build-time.sh` on a build in parts (ADR-0015) belong to no requirement.
- `tests/cases/adts/a_type_written_with_more_arguments_than_its_parameters_stops_at_its_signature.ridgun`, `tests/cases/adts/a_type_written_with_fewer_arguments_than_its_parameters_stops_at_its_declaration.ridgun`, `tests/cases/adts/a_type_with_parameters_is_written_alone_or_with_all_its_arguments.ridgun` → FR-COMP-013 point 1, the number of arguments: more or fewer than the parameters stop the build at the declaration that writes them; alone, with all of them, as inputs grouped by the patterns, and as an output in parentheses beside another type, they build (FINDINGS A152).

## Not covered here (to avoid duplication)
- Point 5, the cached runtime image in `/tmp`: no test. Point 6: WR-001 (the arity message), CH-001 (the parse error with file and function) and RG-104 (direct dependencies before nested ones) have no test in this TS.
- see TS-COMP-009 for agents (the first marker of the two cases) and TS-COMP-001 for `||map` / `||filter` against `map` / `filter`.
- see TS-COMP-011 for closures made in a long loop (`function_value_given_more_arguments_in_a_long_loop.ridgun`).
- see TS-COMP-012 for the section 8 of `test lib and plugins.ridgun` (RG-095).
