---
id: TS-COMP-052
title: The fixed tables of the back ends hold, so no build checks them again
level: functional
covers: [FR-COMP-047]
status: automated
automated_in:
  - src/test/ridgun/test back tables.ridgun
  - tests/runtime/run-back-tables.sh
---
# TS-COMP-052 — The fixed tables of the back ends

Step 0.2b of `docs/compiler/design/08-migration.md` (TASK-0169): no stage prints or exits. Some
checks of the back ends were not about the program: they asked whether the compiler's own tables
match its own runtimes. Those are facts of the compiler, the same for every program, so they are
proved here once, and the writers are total on them (up to 1.1.68.28 every build checked them and
ended the process on a miss).

## Preconditions / fixtures
- `bin/ridgunc`; run `sh tests/runtime/run-back-tables.sh` from the repository root (the gate runs
  it as the group `back-tables`).

## Expected results (map to acceptance criteria)
| AC | Aspect | Check | Expected |
|---|---|---|---|
| AC-1 | result | the end of the x86-64 jump table of the IR runtime (`rt table vaddr` + its length) | equals `x86 flat base`, where the runtime was linked |
| AC-2 | result | every global of the WebAssembly runtime module; the heap base the writer reads | each set by a constant expression; the heap base a constant |
| AC-3 | errors | the 76 syscall sites of the Windows runtime (`win rt sites`) | each holds 15, 5; in ascending order |
| AC-4 | errors | the sites each routine of the x86-64 encoder records (`x86 syscall sites`, for 1 200 built-ins and the sorts and indexes), in the code the encoder writes | each holds 15, 5 |
| AC-5 | neighbours | `patch ud2` over the Windows runtime | each site becomes 15, 11; no other byte changes; the length is the same |
| AC-6 | targets | every entry of the runtime the WebAssembly encoder names, read from the source of `wasm.ridgun` | exported by the runtime module (57 names on 2026-12-13) |
| AC-7 | errors | a pair 15, 11; sites out of order; a global set by a call; a name the module does not export | each seen; the name alone is printed |

Not covered here: speed and memory (the checks read fixed tables, the same for every program, and
the builds no longer run them); the entries of contexts and shared values, which the WebAssembly
runtime does not export and the encoder does not name.
