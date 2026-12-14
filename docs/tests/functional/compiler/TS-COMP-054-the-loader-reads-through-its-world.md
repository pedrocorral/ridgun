---
id: TS-COMP-054
title: The loader of the program reads only through the world the driver gives it
level: functional
covers: [FR-COMP-047, FR-COMP-028, FR-COMP-029]
status: automated
automated_in:
  - src/test/ridgun/test loader world.ridgun
  - tests/runtime/run-loader-world.sh
---
# TS-COMP-054 — The loader reads through its world

Step 0.2b of `docs/compiler/design/08-migration.md` (TASK-0169) and 04 stage 3: the driver gives the
reading, and the stage does no I/O itself. The loader of the program (front/meaning/modules) reads
files, lists folders and knows the working and home folders and the `build.ridgun` of the project
only through an `RgWorld`. The driver makes one from the disk (`disk world`); this test makes one
from texts in memory, so the loader is tested with values in and values out.

## Preconditions / fixtures
- `bin/ridgunc`; run `sh tests/runtime/run-loader-world.sh` from the repository root (the gate runs
  it as the group `loader-world`).

## Expected results (map to acceptance criteria)
| AC | Aspect | Check | Expected |
|---|---|---|---|
| AC-1 | result | an entry that imports a module beside it | the prelude, the module, the entry, in that order |
| AC-2 | errors | an entry the world does not have | no program |
| AC-3 | errors | an import found nowhere | its edge names no file |
| AC-4 | errors | in a project with no dependencies, an import of a module of the package `pk` in `.stable/deps` | the message names `pk` as not listed by build.ridgun |
| AC-5 | neighbours | a module imported by two files | read once |
| AC-6 | neighbours | an import by a relative path and one by the absolute path of the same file, with the working folder of the world | one file; with another working folder, two (the check fails) |
| AC-7 | targets | outside a project, a module only in `<home>/.omni/lib` | found there |
| AC-8 | speed | a chain of 10 000 and of 20 000 modules, each importing the next | 20 000 less than 3 times 10 000, plus 300 ms (1 405 ms and 704 ms on 2026-12-13) |
| AC-9 | memory | peak resident memory at n, 2n and 3n | the peak at n, 2n and 3n grows by two steps, the second under 1.2 times the first and the first at least 4 096 KB (growth.sh), n = 10 000 |

Not covered here: the disk itself (`disk world`, driver/pipeline: every build of the suites reads
through it); bundles (`.rglib`), which the groups `modules` and `imports` build from files; an
ambiguous import in two packages (run-modules.sh).
