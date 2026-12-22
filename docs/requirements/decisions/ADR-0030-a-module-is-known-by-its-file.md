---
id: ADR-0030
title: A module is known by its file, not by the last part of its path
status: accepted
date: 2026-12-08
supersedes: []
affects:
  - src/main/ridgun/lib/front/read/parser.ridgun (the loader of imports, `parse items loop`)
  - FR-COMP-012 (point 1: the canonical name of a module)
  - FR-COMP-032 (point 6: a file is one module)
  - FINDINGS A54, A60 (RG-126)
  - FINDINGS A119 (RG-132): point 6, the loader of libraries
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
2. (The first build of 1.1.40 broke this point, naming every module by the base name of its file too; 1.1.41 restores it, ADR-0036 point 5, FINDINGS A129.)
   **An importer names an imported file by the module it declares, else by its base name, or by the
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

6. **The loader of libraries knows a module by its file too** (added on 2026-12-11, RG-132). Up to
   1.1.38 it knew an import by its spec as written, and took a name in a `module ::` line of a file
   it had read for a file: `import kit` (the bundle `kit.ridgunlib`) and `import kit/server/srv` (the
   file in the package's folder `kit/`) read `srv` twice, and in the other order the bundle was not
   read, because `srv` says `module :: kit`. Now:
   - the loader finds the file of an import before it decides, in the order it had (a bundle beside
     the importer, a module of the project, a bundle or a module of a package), and keys it by its
     path without `.` and `..` parts;
   - a bundle holds the files of the project that built it. In a build folder (`target/bundles`,
     `target`, `build`, `dist`: where the search of a bundle looks in a project and in a package,
     FR-COMP-028 point 2) that project is the folder above the build folder; elsewhere a bundle
     `<dir>/<P>.ridgunlib` holds the folder `<dir>/<P>`, where `stable deps` puts the package
     (FR-COMP-029 point 2). Each `@__rg_mod_enter__ <name> "<file>"` of the bundle is the file
     `<file>` of that folder, marked as read with the bundle; a bundle read after one of its files
     leaves that file out, with the files entered inside it. Amended on 2026-12-11 for 1.1.42
     (FINDINGS A134): the first text said `<dir>/<P>` in every place, so a package with its bundle
     in `target/bundles/` and its sources in its folder had each file under two paths, and an
     import of the package and one of a path inside it read the file twice. The writer of a bundle
     records each file by its path from the folder where the build ran, the folder of the project
     when `stable build lib` builds it, which is why that folder, and not the place of the bundle,
     is the base. Not chosen: copying the sources beside each bundle
     (a second copy of every file, and the bundle no longer one file);
   - a spec found nowhere is answered, as before, by a module of that name already read.
   Options weighed: reading every module of a package from its bundle (an import of `kit/server/srv`
   would read all of `kit` and enter it under the name `srv`, so the names of a module would depend
   on which import came first); keying by the module a file declares (every file of Solstice declares
   `module :: solstice`, so one file would stand for all). The file is what both reach.
   Libraries are still entered by their base name (they carry their canonical names); a file of a
   package read from its folder is entered as before.

7. **A file held by a bundle is known by its project and its path in it, wherever the bundle
   lies** (added on 2026-12-22 by the requirements session; FINDINGS E651). Point 6 gives a held
   file a path on disk from the place of its bundle. Two bundles of one project that lie in two
   folders then give one file two paths, and it is read as two files of one module: lib `bbb`
   imports lib `aaa` of its project, each is built as a bundle, and a program that imports both
   gets every function of `aaa` twice. So:
   - a file is known by the pair of its project and its path from the folder of that project.
     The project of a file on disk is the nearest folder above it that holds a `build.ridgun`,
     known by the name that file gives. The writer of a bundle records the name of the project
     once, beside the paths it records already, and a digest of the text of each file;
   - two reaches of one pair are one file, read once: by two bundles, or by a bundle and the
     source on disk, in any order. The first reach enters it and a later one leaves it out, as
     point 6 says for a bundle read after one of its files;
   - the two must hold the same text. When the digests differ the build stops, and the message
     names the file, both places it was reached from, and says that one was built from another
     text of it and is to be built again. A build never takes the first and goes on (law 5);
   - a file of no project (a lone file, no `build.ridgun` above it) is known by its path, as
     before;
   - a bundle written before this rule records no project: it is read by point 6, and the
     message of a file read twice says that the bundle is to be built again.
   Two definitions of one function are a diagnostic at the second, with both places, from
   whatever cause: they never reach the lowering as an internal error.
   Not chosen: the path on disk alone (it is where a bundle was put, not what a file is); the
   text alone (two files of two projects with the same text would be one module); the name the
   file declares in `module ::` (point 6 says why not: every file of a library declares one
   name).

## How it is checked
Cases first, in `tests/runtime/run-modules.sh` (on 1.1.24: 2 of 5 pass): RG-126 as reported
(prints `1021`; 1.1.24 prints 2003); the same with `import forum/router as forum` (1.1.24: does not
build); two declared modules of one base name whose names meet (passes on 1.1.24, kept as a
neighbour); A54 in both orders of the imports (the order with `util` first does not build on 1.1.24). Every case of the suite gives what it gave.

## Consequences
- What a file sees no longer depends on the names of files in other folders.
- A canonical name changes only where two files share a base name, and then only for the second.
- The loader keeps a map from base names to files (one entry for each file imported).
- Not decided here: the graph of separately parsed modules (option 4). Decided by ADR-0036 (1.1.40):
  each file is read once, known by its path, and parsed alone; the keys of points 1 and 3 are the
  stems of the files (`stem__N` for a second file of one stem), the aliases of point 2 are recorded
  under the importing file, and point 4 (a spec seen only when found) no longer depends on the order
  of the imports, because every import of every file is found before any file is parsed.

## Progress
- Accepted by the user on 2026-12-08. Built in 1.1.25 (TASK-0119): `file mod key`, `record file key`,
  `module of file`, `name imported file`, `export target` and `mod alias marker at` in
  `parser.ridgun` (docs/compiler/parser.md); the enter marker pushes the key of the file; the
  import and alias markers with a path name the module of that file; `append own rg local` marks
  a spec as seen only when it was found. Libraries and bundles are entered as before, by their
  base name (they carry their canonical names). The 5 cases of `run-modules.sh` pass (2 on 1.1.24),
  and the other 34 module cases give what they gave.
- 1.1.68 (2026-12-12), point 6 as written, now built (FINDINGS A180, A181): the path of a file is written without `.` and `..` everywhere, not only in its key (`try read candidate`), and a file found by an import looks for its imports from its own folder (`file folder`), so "beside the importer" is beside the file that writes the import whatever program is built.
- 1.1.42 (2026-12-11), point 6 amended (FINDINGS A134): `bundle folder` gives the project above
  the build folder; one joiner of the paths of a bundle, `held file path`. A case in
  `tests/runtime/run-modules.sh` (a package with its bundle in `target/bundles/`).
- Point 6 built in 1.1.39 (FINDINGS A119): `find rglib import`, `append rglib found`, `path key`,
  `held file keys`, `without held files` and one reader of candidates, `try read candidate`, in
  `parser.ridgun` (docs/compiler/parser.md). Three cases in `tests/runtime/run-modules.sh` (both
  orders, and a module of the program that imports the package); on 1.1.38 none passes.
