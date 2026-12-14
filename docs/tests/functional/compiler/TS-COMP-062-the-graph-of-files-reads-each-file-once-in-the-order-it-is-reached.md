---
id: TS-COMP-062
title: The graph of files of stage 3a reads each file once, the prelude first, in the order files are first reached, each import found by the one ordered search, in time and memory that grow as the files
level: functional
covers: [FR-COMP-028, FR-COMP-029, FR-COMP-024, FR-COMP-047]
status: automated
automated_in:
  - src/test/ridgun/test files.ridgun
  - tests/runtime/run-files.sh
---
# TS-COMP-062 — The graph of files reads each file once, in the order it is reached

Step 2b of `docs/compiler/design/08-migration.md` (TASK-0187) and 04 stage 3a: `files`
(`front/meaning/files`) over a world the driver gives (`RgWorld`); `closure from` (`common/graph`).
The build does not read through it yet: the checks give it a world made of a map of paths to texts.

## Preconditions / fixtures
- `bin/ridgunc`; run `sh tests/runtime/run-files.sh` from the repository root (the gate runs it as the
  group `files`).

## Acceptance criteria
- AC-1: the prelude is file 0 and the entry file 1.
- AC-2: an entry that imports two files that import each other reads each file once, in the order
  first reached; no diagnostic.
- AC-3: each import names the file found, at the byte of its item; `import prelude` adds no edge.
- AC-4: an import found nowhere is no error at this stage; the files read are the prelude and the
  entry.
- AC-5: `import lib/db/store` finds `lib/db/store.ridgun` (FR-COMP-028 point 1).
- AC-6: `import util`, which the packages `pk1` and `pk2` both have, is the error of FR-COMP-028 AC-1,
  at the import.
- AC-7: an import that finds a bundle is an error at the import: the graph opens no bundle.
- AC-8: a file that does not read gives the diagnostics of S, in that file.
- AC-9: both targets pass the unit checks.
- AC-10: a chain of 1 000, 2 000 and 3 000 files reads n + 2 files; the instructions (the same n) and
  the peak (20 000, 40 000 and 60 000) grow as n (tests/runtime/growth.sh).

## Not covered
The search over a real file system (tests/runtime/run-loader-world.sh and tests/cases/modules and
packages read it through the loader of the build); bundles.
