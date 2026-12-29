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
The build reads every program through it; the checks give it a world made of a map of paths to texts.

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
- AC-7: a bundle of form 2 leads to every file it holds, the own file first, and the import names
  that file; an import of one of its files by another is no new edge; its other imports are looked
  for from the folder of the file. A bundle of form 1: the imports written beside the text, at the
  start of the file. A bundle with no header is one file. A bundle that holds no file is an error at
  the import (ASSUMPTIONS A44).
- AC-8: a file that does not read gives the diagnostics of S, in that file.
- AC-11: an import of a file of the project that the project does not have names a module a file of
  the project declares (a module line, or the stem of a file with none), and no file is read for it,
  even when two packages have it; else the packages answer it once the files of the project are
  read, and the files they give come after those of the project (ADR-0036 point 5).
- AC-13: an empty file is a file: an import of it reads it, and the search does not go on to a
  later candidate of that name (a package that has it); an import that two packages have is
  ambiguous when the file of one is empty; an empty build.ridgun makes a project, so a package it
  does not list is said of an import the packages hide (FINDINGS E90).
- AC-12: a path from the working folder and one from the root of the disk name one file; with another working folder,
  two.
- AC-14 (ADR-0030 point 7): a bundle records, for each file, its project, its path in it and the
  digest of its text. A file reached by two bundles, or by a bundle and the disk of its project, in
  any order, is read once, and every import of it names it by the path it was first reached by; one
  path in two projects is two files, also inside one bundle; a file of no project is known by its
  place. A file reached with two texts, and a path that names two files, each stop the build with one
  message that names both places. `tests/runtime/run-modules.sh` has the same with real bundles.
- AC-15 (errors, FR-COMP-029 point 3): a `build.ridgun` that does not read stops the build with the place and the words of its first fault: that of the
  working folder at the start of the entry, that of a package at the import that reaches it, once however many files reach it. An empty one is no
  fault. `tests/runtime/run-modules.sh` has both on the disk (FINDINGS E1009).
- AC-9: both targets pass the unit checks.
- AC-10: a chain of 1 000, 2 000 and 3 000 files reads n + 2 files; the instructions (the same n) and
  the peak (60 000, 120 000 and 180 000) grow as n (tests/runtime/growth.sh).

## Not covered
The search over a real file system (tests/cases/modules and packages, through the build); a bundle on a real file
system (tests/runtime/run-modules.sh, through the build).
