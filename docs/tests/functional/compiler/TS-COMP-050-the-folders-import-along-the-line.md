---
id: TS-COMP-050
title: The folders of the compiler import along the line of the stages, and an import against it is refused
level: functional
covers: [FR-COMP-047]
status: automated
automated_in:
  - tests/runtime/run-lint.sh
  - src/main/ridgun/lib/tools/lint.ridgun
---
# TS-COMP-050 — The folders import along the line

Step 0.3 of `docs/compiler/design/08-migration.md` (TASK-0170): rule S1 of 01 §9 and the line of
folders of 02 (the design is ADR-0047). A folder of `src/main/ridgun/lib` imports `common/` and the
folders to its left, never one to its right, so no cycle between folders can be written. The check
reads the import lines until `ridgunc lint` does it.

## Preconditions / fixtures
- The sources; run `sh tests/runtime/run-lint.sh` from the repository root (from 1.1.68.44 `ridgunc lint` reads the line over S; `run-imports.sh`, which read the import lines with `awk`, is gone) (the gate runs it as
  the group `imports`). It builds nothing.

## Steps / inputs
Every `import` line of every `.ridgun` file of the library, read with its folder and the folder of
the module it names; then two copies of the library, each with one import added against the line.

## Expected results (map to acceptance criteria)
| AC | Aspect | Check | Expected |
|---|---|---|---|
| AC-1 | result | every import of the compiler | each names `common/`, its own folder, or a folder to its left |
| AC-2 | errors | a copy where `front/check/typecheck` imports `back/out/elf64` | refused, with the file, the import and the two folders named |
| AC-3 | errors | a copy where `middle/lower/compiler` imports `tools/formatter` | refused the same way: a stage never imports `tools/` |
| AC-4 | context | `back/runtime` (generated data) and `tools/` | `back/runtime` stands before `back/gen` (FINDINGS E61); `tools/` imports `common/`, `front/read` and `front/meaning` only; a folder module (`x/mod.ridgun`) is found by its folder |

Not covered here: cycles between files of one folder (allowed by step 0; step 4 removes those of
`middle/lower`); imports written with `as` or qualified names, which the compiler does not use; the
I/O ratchet (TS-COMP-028).
