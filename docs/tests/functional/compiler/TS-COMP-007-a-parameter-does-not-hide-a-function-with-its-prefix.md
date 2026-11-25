---
id: TS-COMP-007
title: A parameter or local named x does not hide a function whose name starts with x_
level: functional
covers: [FR-COMP-005]
status: automated
automated_in:
  - tests/cases/names/param_prefix_does_not_hide_underscore_fn.ridgun
  - tests/cases/names/parameter_shadows_top_level.ridgun
---
# TS-COMP-007 — A parameter does not hide a function with its prefix

## Preconditions / fixtures
- The compiler `bin/ridgunc` is built (or `RIDGUNC` names another build).
- The LLVM tools (`opt`, `llc`) and `ld` are installed. The runner builds the case for LLVM and for the pure x86-64 encoder (`--target x86_64-elf`).
- Run the group: `sh tests/run-groups.sh names`.
- Run the same case for WebAssembly: `FLAGS=--wasm sh tests/run-groups.sh names`.
- The case carries `-- no-strict`: the runner builds it without `--strict`, because its function names hold `_`.

## Steps / inputs
| Test file | What it checks |
|---|---|
| `tests/cases/names/param_prefix_does_not_hide_underscore_fn.ridgun` | A parameter `page` does not hide the function `page_default_size`. A parameter `ip` does not hide `ip_is_local`. A local `text` does not hide `text_join_all`. A local `pipe` does not hide `pipe_read`. Each call gives the value of the function (register item RG-102). |

The number of this TS is not the number of the requirement it covers. The `source:` line of the case names FR-COMP-005, and the case has nothing of FR-COMP-007 (PAL primitives and `with timeout`).

## Expected results (map to acceptance criteria)
- FR-COMP-005 AC-1 → not proven by an automated test of this TS. See TS-COMP-005 (`tests/cases/adts/shared_constructors.ridgun`).
- FR-COMP-005 AC-2 → not proven by an automated test of this TS. See TS-COMP-005 (`tests/cases/adts/expand_and_merge.ridgun`, `tests/cases/adts/expand_record.ridgun`).
- FR-COMP-005 AC-3 → not proven by an automated test of this TS. See TS-COMP-005 (`tests/cases/adts/expand_and_merge.ridgun`).
- FR-COMP-005 AC-4 → not proven by an automated test of this TS. See TS-COMP-005 (`tests/cases/adts/type_name_variants.ridgun`).
- FR-COMP-005 AC-5 → partly: `param_prefix_does_not_hide_underscore_fn.ridgun` proves that names with `_` are declared and called when `--strict` is off (statement, point 5), also when a parameter or a local has the first word of the name. Missing: multi-word names with spaces (TS-COMP-005), the builtin calls with spaces, and the suite file names with spaces.
- beyond the criteria → the rule "a variable `x` is not the function `x_...`" is not written in FR-COMP-005. The case proves it for a parameter, for a local, and for the names `text` and `pipe`.

## Not covered here (to avoid duplication)
- see TS-COMP-005 for operator words and keywords inside function names, and for a function of the program with the name of a builtin (FR-COMP-007 AC-5).
- see TS-COMP-011 for a function whose name is also the name of a parameter of other functions, and for names that differ only in the middle.
- see TS-UNIT-001 for a pipe into a local named like a record field.
- FR-COMP-007 AC-1 to AC-4 are not in this TS, in spite of its number: see TS-COMP-005.

## Tests that got the marker on 2026-11-25
These files proved a criterion of this TS, or a point of its requirement, and carried no marker. They carry `@tests TS-COMP-007` now and are in `automated_in`. What each one proves, as it was written when the list was made:

- `tests/cases/names/parameter_shadows_top_level.ridgun` → the neighbour rule (a parameter named like a function without arguments is the parameter). No criterion of FR-COMP-005 states it, and its `source:` line names no requirement.
- The other tests that name FR-COMP-005 carry the marker of TS-COMP-005 and are listed there.
