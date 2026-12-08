---
id: ADR-0030
title: A module is known by its file, not by the last part of its path
status: accepted
date: 2026-12-08
supersedes: []
affects:
  - src/main/ridgun/lib/parser.ridgun (the loader of imports, `parse items loop`)
  - FR-COMP-012 (point 1: the canonical name of a module)
  - FR-COMP-032 (point 6: a file is one module)
  - FINDINGS A54, A60 (RG-126)
  - TASK-0119
---
# ADR-0030 — A module is known by its file, not by the last part of its path

## Context
The loader pastes each imported file into one text between marker lines. A file is entered as the
module named by the last part of its path (`mod name of spec`: `app/router` and `forum/router` are
both `router`). A file that declares `module :: forum` while entered as `router` makes `router` and
`forum` one module in both directions (`add mod rename`, the `__ren__:` entries). So a file without
`module ::` and a file of the same base name that declares a module become one module: the app's
`router` is `forum` too, and `forum`'s `home` is one of its own names (RG-126, FINDINGS A60, checked
on 1.1.24 by renaming the files). Two files of one base name that both declare a module (`px2/db`
as `mm`, `vk/db` as `vk`, each with `home`) keep their names apart on 1.1.24 (checked); the key they
share is still one module for the loader.
FR-COMP-032 point 6 already says "a file is one module"; FR-COMP-012 point 1 says the canonical name
is the base name. They disagree when two files share a base name.
A54, in the same loader: a spec is marked as seen before it is known to be found, so a later import
that would find it adds only a marker, and the module is never read.

## Options considered
1. **A rule for this case** (a file without `module ::` never merges with a declared module).
   Leaves two declared modules (`px2/db` as `mm`, `vk/db` as `vk`) merged through `db`.
2. **Every module keyed by its whole path** (`app__router`). One rule, no state; but every
   canonical name of a module changes (`db.connect` becomes `px2__db.connect` where names collide),
   with the libraries built before as bundles, which carry those names.
3. **A key of its own for each file** (chosen): the base name for the first file of that base name
   the loader enters, the base name with a number for each other file of that base name
   (`router__2`), in the order of entry. A program whose files have different base names keeps
   every name it has today.
4. **Each module parsed alone, as a node of a graph of files** (the first plan of TASK-0119). It
   would also remove the marker lines; it is a rewrite of the loader and of `parse items loop`, and
   it is not needed for A54 and A60. Kept for later, with its own decision.

## Decision
Option 3.
1. **A file is entered with a key of its own**, as above. The loader keeps, for each base name, the
   files entered with it and their keys; the same file reached by two specs (`util` from the
   program's folder and `../lib/util` from `sub/`) is one file, by its found path.
2. **An importer names an imported file by the module it declares, else by its base name, or by the
   name after `as`**: an alias in the importer's scope to the key of that file. In a file that
   writes `import forum/router`, `forum.entry` works, and `import forum/router as forum` gives
   `forum.entry` too (on 1.1.24 it gives "undefined function 'router.entry'"). As on 1.1.24, a
   declared module is not named by the base name of its file (`router.entry` does not build).
3. **`module :: X` makes the key of its file and X one module**, as today: now that the key is the
   file's, this joins only that file with X. Files that declare one name are one module (ADR-0026
   point 1).
4. **A spec is seen only when it was found** (A54). A spec not found leaves the deferred import, and
   a later import that finds it reads it.
5. FR-COMP-012 point 1 changes: a module is its file, or the name its files declare; its base name
   is the name its importers use for it, not what it is.

## How it is checked
Cases first, in `tests/runtime/run-modules.sh` (on 1.1.24: 2 of 5 pass): RG-126 as reported
(prints `1021`; 1.1.24 prints 2003); the same with `import forum/router as forum` (1.1.24: does not
build); two declared modules of one base name whose names meet (passes on 1.1.24, kept as a
neighbour); A54 in both orders of the imports (the order with `util` first does not build on 1.1.24). Every case of the suite gives what it gave.

## Consequences
- What a file sees no longer depends on the names of files in other folders.
- A canonical name changes only where two files share a base name, and then only for the second.
- The loader keeps a map from base names to files (one entry for each file imported).
- Not decided here: the graph of separately parsed modules (option 4).

## Progress
- Accepted by the user on 2026-12-08. Built in 1.1.25 (TASK-0119): `file mod key`, `record file key`,
  `module of file`, `name imported file`, `export target` and `mod alias marker at` in
  `parser.ridgun` (docs/compiler/parser.md); the enter marker pushes the key of the file; the
  import and alias markers with a path name the module of that file; `append own rg local` marks
  a spec as seen only when it was found. Libraries and bundles are entered as before, by their
  base name (they carry their canonical names). The 5 cases of `run-modules.sh` pass (2 on 1.1.24),
  and the other 34 module cases give what they gave.
