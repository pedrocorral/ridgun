---
id: TS-COMP-052
title: The runtime defines every entry of its table, and a module or object that lacks one is refused by name
level: functional
covers: [FR-COMP-047, FR-COMP-043, FR-COMP-026]
status: automated
automated_in:
  - src/main/runtime/build-linux.sh
  - src/test/ridgun/test encoder.ridgun
  - src/test/ridgun/test wasm.ridgun
---
# TS-COMP-052 — The runtime and the table of its entries

The table of the entries of the runtime (back/runtime/entries) is written from the registry; the
runtime (`core/entries.ll`) exports one function for each line. The build of the runtime proves
they agree once, and the writers refuse by name what a runtime does not give, so no build of a
program checks the table again.

## Preconditions / fixtures
- LLVM tools for the build of the runtime; `bin/ridgunc` for the unit tests
  (`bin/stable test`).

## Expected results (map to acceptance criteria)
| AC | Aspect | Check | Expected |
|---|---|---|---|
| AC-1 | result | `build-linux.sh`: the symbols of the object of the runtime, for each processor | none undefined but the weak start of the program |
| AC-2 | errors | `test encoder`: the link of objects of which none defines a name called | the fault names the name (`no object defines 'g'`) |
| AC-3 | errors | `test encoder`: the link of objects with no start | the fault names `_start` |
| AC-4 | errors | `test wasm`: a module of the runtime with no table | the writer refuses it, naming the table |

Not covered here: the wasm32 runtime built by `build-wasm32.sh` against the same table, checked
only by the run of a module (`test wasm backend`).
