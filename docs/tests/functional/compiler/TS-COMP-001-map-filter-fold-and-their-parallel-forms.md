---
id: TS-COMP-001
title: map, filter and fold take functions by name, and the parallel forms give the same lists in the same order
level: functional
covers: [FR-COMP-001]
status: automated
automated_in:
  - tests/cases/functions/builtin_passed_to_map.ridgun
  - tests/cases/lists/parallel_map_and_filter_match_the_sequential_ones.ridgun
---
# TS-COMP-001 — map, filter and fold, and their parallel forms

## Preconditions / fixtures
- The compiler `bin/ridgunc` is built (or `RIDGUNC` names another build).
- The LLVM tools (`opt`, `llc`) and `ld` are installed. The runner builds each case for LLVM and for the pure x86-64 encoder (`--target x86_64-elf`).
- Run the two groups: `sh tests/run-groups.sh functions lists`.
- Run the same cases for WebAssembly: `FLAGS=--wasm sh tests/run-groups.sh functions lists`.
- Every build uses `--strict`.

## Steps / inputs
| Test file | What it checks |
|---|---|
| `tests/cases/functions/builtin_passed_to_map.ridgun` | A builtin function given by name to `map` and to `fold` runs: `int to str` and `str len` through `map`, `str concat` through `fold`. |
| `tests/cases/lists/parallel_map_and_filter_match_the_sequential_ones.ridgun` | `\|\|map` and `\|\|filter` give the same lists as `map` and `filter`, in the same order. The lists are empty, short, of exactly 8 elements, of odd length and of 1 000 elements. The functions are named functions, closures and a function that gives texts. A `\|\|map` runs inside a `\|\|map`. A list is used again after a `\|\|map`. |

## Expected results (map to acceptance criteria)
- FR-COMP-001 AC1 → partly: `parallel_map_and_filter_match_the_sequential_ones.ridgun` proves that `||map f xs` equals `map f xs` for a named function of `Int`. It does not print the values `[1, 4, 9, 16]` of the criterion. The unmarked case `tests/cases/lists/map_filter_fold.ridgun` prints them.
- FR-COMP-001 AC2 → partly: `parallel_map_and_filter_match_the_sequential_ones.ridgun` proves that `||filter p xs` equals `filter p xs`, and it prints `[2, 4, 6, 8, 10, 12]` for the even numbers of 1 to 12. It does not use the list `[1, 2, 3, 4]` of the criterion. The unmarked case `tests/cases/lists/map_filter_fold.ridgun` does.
- FR-COMP-001 AC3 → partly: `builtin_passed_to_map.ridgun` proves a left `fold` with the builtin `str concat` (`abc`). No test of this TS runs `fold add 0 [1, 2, 3, 4]`. The unmarked case `tests/cases/lists/map_filter_fold.ridgun` does.
- beyond the criteria → `builtin_passed_to_map.ridgun` proves that a builtin is a function value like a function of the program (statement, point 1). `parallel_map_and_filter_match_the_sequential_ones.ridgun` proves the order of the result for empty lists, closures that capture a local, nested `||map`, and a list that has two uses.

## Not covered here (to avoid duplication)
- see TS-COMP-002 for the second marker of `builtin_passed_to_map.ridgun`.
- see TS-COMP-011 for the cost of calls and for function values called with more arguments than parameters.
- see TS-COMP-021 for `sort by`, and TS-COMP-024 for the list helpers of the prelude.
- see TS-COMP-009 for agents. FR-COMP-009 AC-5 names the worker pool that `||map` and `||filter` use.
- This TS does not measure that `||map` uses more than one thread.

## Tests without a marker that belong here
- `tests/cases/lists/map_filter_fold.ridgun` → FR-COMP-001 AC1, AC2, AC3 (the exact values of the criteria).
- `tests/cases/lists/parallel_map_filter.ridgun` → FR-COMP-001 AC1, AC2 (order kept on 2 000 elements).
- `tests/cases/functions/function_values.ridgun` → FR-COMP-001 statement point 1 (a function name is a value); no criterion states it.
- `tests/cases/functions/function_value_with_list_argument.ridgun` → FR-COMP-001 statement point 1; no criterion states it. It also names FR-COMP-009.
- `src/test/ridgun/test core language.ridgun` → it carries `@tests FR-COMP-001`, a requirement id in the place of a TS id. This TS did not check which criterion it proves.
