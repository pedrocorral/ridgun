---
id: ADR-0036
title: A program is a graph of files; an import holds in the file where it is written
status: accepted
date: 2026-12-11
supersedes: [the pasted text with marker lines of ADR-0030 option 3 and of ADR-0034 (the keys of files, ADR-0030 points 1 to 4 and 6, stay); the bundle text of ADR-0010 point 2 and FR-COMP-006 point 1 (written as `-- RIDGUNLIB2`; `-- RIDGUNLIB1` and `.rglib` still read); FR-COMP-028 "an import that names no existing module is not reported by itself"]
affects:
  - src/main/ridgun/lib/front/read/parser.ridgun (the loader, `parse items loop`, the scope of a module)
  - src/main/ridgun/lib/front/read/lexer.ridgun (the marker lines; `tokenize file`)
  - src/main/ridgun/lib/front/check/typecheck.ridgun (`check strict files`)
  - src/main/ridgun/lib/middle/lower/compiler.ridgun (`emit rglib file`, the key of the cache of executables)
  - src/main/ridgun/ridgunc/main.ridgun (the commands that load a program)
  - FR-COMP-012 (points 1 to 3, AC-5), FR-COMP-024 (requirement 2), FR-COMP-028 (point 1), FR-COMP-032 (points 1 and 6), FR-COMP-006 (points 1 and 3)
  - ADR-0004, ADR-0010, ADR-0026, ADR-0028 (rules 1 and 7), ADR-0030, ADR-0031 (rule 1)
  - docs/lang/spec.md (the modules), docs/book/en/06 (module namespaces)
  - FINDINGS A102 (RG-120), A119 (RG-132)
  - TASK-0119
---
# ADR-0036 — A program is a graph of files; an import holds in the file where it is written

## Context
The loader pastes every imported file into one text, between marker lines (`@__rg_mod_enter__`,
`@__rg_mod_exit__`, `@__rg_mod_import__`, `@__rg_mod_alias__`, `@__rg_file__`, `@__rg_at__`,
`@__rg_user_src__`). One pass reads that text with a stack of strings (`":key|path"`) and keeps what
it learns as strings in one list (`__imp__:`, `__ren__:`, `__exp__:`, `__key__:`, `__file__:`).
Three faults of 1.1.38 and 1.1.39 come from it. RG-132 (A119): a file read through a bundle and
through its folder was pasted twice; 1.1.39 cuts the files a bundle holds out of its text. RG-120
(A102): the imports of a module are recorded under its name, so every file of the module sees the
imports of the others; and `module :: pub internals` is read as `pub`, one word of the line, which
joined the file to the module of a file named `pub` and gave it that module's imports.

## What earlier decisions say on the same subject
The first text of this decision (1.1.40) was written without them, and broke four of them (FINDINGS
A127, A129, A130, and the place of the declarations before a `module ::` line). Each is kept here,
or changed on purpose, with its reason.
- **ADR-0004, FR-COMP-024**: the prelude is the last tier before the built-ins. Kept. Only how it is
  added changes: it is the first file of the graph, not a text pasted after the imports.
- **ADR-0010, FR-COMP-006 point 1**: a bundle starts with `-- RIDGUNLIB1` and holds the source with
  its imports expanded. Changed (point 2): a bundle holds each file as written. Both bundles, and
  `.rglib`, are read.
- **ADR-0026 point 1**: files that declare one module share its names; importing one of them does
  not read the others. Kept: what a module offers is the names of those of its files that the
  program reads, as since 1.1.13. A module of several files is imported by its entry file.
- **ADR-0028 rule 1**: a module name is one word. Kept. **Rule 7**: a module word after a module word
  is a submodule. A `module ::` line of several words therefore declares a submodule (decided by the
  user on 2026-12-11; point 3). The first text said "all its words joined as one name", against both.
- **ADR-0030 points 1 to 4**: a file has a key of its own; an importer names an imported file by the
  module it declares, else by its base name, or by `as`; a declared module is not named by the base
  name of its file. Kept (point 5); the first build of 1.1.40 named every module by the base name of
  its file too (A129). **Point 6**: a bundle `<dir>/<P>.ridgunlib` holds the files of the folder
  `<dir>/<P>`. Kept (point 2).
- **ADR-0031 rule 1, FR-COMP-012 point 3, FR-COMP-032 point 1**: own names, then direct imports, then
  what they offer with `export`, each its own tier, then the prelude and the built-ins. Kept; only the
  imports are the file's (point 5). The first text merged the two tiers of imports in its words; the
  code kept them apart (a direct import wins over an `export`, in 1.1.39 and in 1.1.40).
- **FR-COMP-012 point 1**: a `module ::` line sets the module of the declarations after it. Kept
  (point 3): the declarations before the first `module ::` line are in the module of the file.
- **FR-COMP-012 point 2**: an alias holds in the importing module. Changed with the imports: it holds
  in the file (point 5), by the decision of the user.
- **FR-COMP-028 point 1**: a path is read from the folder of the importing file. Kept (point 1).
  **"An import that names no existing module is still not reported by itself"**: changed on purpose
  (point 5): it is an error at its line, because an import that brings nothing would otherwise leave
  a name of the prelude or a built-in to answer for the name it was meant to bring.
- **ADR-0033, ADR-0035**: the built-ins are the last tier; every error has its place. Kept.
- **FR-COMP-028 point 4, FR-COMP-029 point 2**: a module of the project comes before any package.
  Kept, and now whatever the order (point 1): 1.1.39 kept it only for a module read before the import
  line, and the first build of 1.1.40 not at all (A132). **ADR-0030 point 6** ("a spec found nowhere is
  answered by a module of that name already read") becomes part of it: such a module answers before
  the packages, read before or after.
- **ADR-0015**: a name in the key of a cache made it miss. The key of the cache of executables holds
  no path (A133).

## Options considered
1. **Keep the pasted text, and add the file to the keys** (`__imp__:app|path`). A102 would build, but
   every rule stays a rule about strings in one list, and RG-132 keeps its cutting of text.
2. **A graph of files** (ADR-0030 option 4, the first plan of TASK-0119). Each file is read once and
   parsed alone; its imports are edges to files. A file read twice cannot happen, a file's scope is
   its own, and the marker lines go.

## Decision
Option 2.

1. **A file is read once.** The loader (`load program`) starts at the program's file. It tokenizes
   each file it reads, takes its import lines from the tokens (an `import` at column 1), finds the
   file each one names (the order of ADR-0030 point 6 and FR-COMP-028 points 1 and 2, unchanged: a
   bundle beside, a module of the folder, a package; a path is read from the folder of the importing
   file, FR-COMP-028 point 1), and reads that file unless it has it already. A file is known by its
   path made absolute from the working folder, with `.` and `..` parts taken away (`path key`): a
   file reached as `util.ridgun` and as `/home/x/util.ridgun` is one file (A124). In the browser the
   working folder is the one the host gives (ADR-0012); the key only has to be the same for one file
   within one build. The files come out with the files they import before them, the prelude first
   (an order of reading; the prelude is still found last, ADR-0004). The places of a file are its
   path (the prelude: `<module prelude>`). A module of the project comes before any package
   (FR-COMP-028 point 4): the project is read first, its imports looked for in the project only; each
   import of the project that no file of it has is then the module of that name when the project
   declares one, else it is looked for in the packages (`resolve pending`), so neither the order of
   the import lines nor that of the files chooses.
2. **A bundle is a folder held in one file.** `<dir>/<P>.ridgunlib` holds the files of `<dir>/<P>`
   (ADR-0030 point 6; `<dir>/<P>` is where `stable deps` puts the package, FR-COMP-029 point 2): each
   file it holds is the file of that path. `.rglib` is read as `.ridgunlib` (ADR-0010). A path is looked for in the
   bundles read so far, then on the disk. A bundle written by `ridgunc build --lib` (`-- RIDGUNLIB2`)
   holds each file of the library once, as written, the library's own file first: a line
   `-- FILE <path>`; for each import that names a file of the bundle, `-- IMPORT <spec>` and
   `-- AT <path>`; then `-- TEXT <n>` and the n bytes of the text. The length, not a closing line,
   ends a text, so no line of a text can be read as a line of the bundle. A bundle of
   `-- RIDGUNLIB1` (each imported file pasted inside its importer, an import written as a marker
   with the path of its file) is read into the same files, `@__rg_at__` giving each file back its
   own line numbers: the bundles built by 1.1.39 and before keep working.
3. **A file is parsed alone**, with its path for every place, its own import lines, and its module:
   the name of its first `module ::` line, else its key (ADR-0030 point 1); the file of the program
   is the root. A `module ::` line sets the module of the declarations after it, up to the next one
   (FR-COMP-012 point 1), so a file may hold several modules (`module :: store` ... `module :: main`
   in one file): the file is cut into sections at its `module ::` lines, and each is read as a file,
   with its module and its scope (`path`, `path#1`, `path#2`, ...). The declarations before the first
   `module ::` line are in the module of the file (the root for the file of the program, as in 1.1.39).
   A module name is one word (ADR-0028 rule 1). A line of several words names a submodule (ADR-0028
   rule 7, decided by the user on 2026-12-11): `module :: pub internals` is the module `internals`
   inside `pub`. A submodule is a module of its own (ADR-0026: its own names and imports, and a
   boundary that is checked): it sees `pub` only by an import, and `pub` sees it the same way. It is
   known by its path of words, `pub/internals`, the way an import names it (`import pub/internals`
   or `import pub.internals`, when no file has that path and a file of the program declares it), and
   a message shows it as written, `pub internals`. A call that names it with its words
   (`pub internals starred s`, ADR-0028 rule 7) comes with the module words of TASK-0117; until then
   a file calls its names after an import of it, or with `as`. A `module ::` line whose name is not
   words is a syntax error at its place. The scope of what a section declares is one value,
   `Scope module file from_a_library`, which the module pass carries in place of the stack of
   strings.
4. **A module is the files that declare its name** (ADR-0026 point 1). Its names are the names every
   one of those files defines. What it offers is its names and, with `export m`, the names of `m`,
   followed to their end (FR-COMP-032 point 2). An import of a file brings the module of that file.
5. **An import holds in the file where it is written** (decided by the user on 2026-12-11, as Scala
   does). In a file of several modules, an import written before the first `module ::` line holds in
   the whole file, and one written in a section holds in that section, as an import at the top of a
   Scala file holds in all of it and one inside a block holds in the block. A body sees, in this
   order, each its own tier (ADR-0031 rule 1, FR-COMP-012 point 3, FR-COMP-032 point 1): its locals;
   the names of its module; the names of the modules its file imports; what those modules offer with
   `export`, followed to their end; the prelude; the built-ins (ADR-0033). The imports of the other
   files of its module are not seen, and neither are the imports of the modules it imports. A name
   two of the modules of one tier offer is an error (FR-COMP-032 point 4). The imports are recorded
   under the scope of the section (`__imp__:<path>`). An importer names an imported module by its
   name, or by the name after `as` (`<path>.<alias>`); a file that declares no module is also named
   by its base name, since its key may be `router__2`; a module a file declares is not named by the
   base name of the file (ADR-0030 point 2: `import forum/router` of `module :: forum` gives
   `forum.entry`, not `router.entry`). An import found nowhere is an error at its line, in the file
   that writes it, unless a file of the program declares a module of that name (a module of several
   files, or a module of a section, imported by its name).
6. **What a file is** travels with what comes from it: a function and a type keep the file they are
   written in (its scope) beside their module. "From a library" is a fact of the file (found by the
   route of a bundle or of a package, held by a bundle, or the prelude), not of a place in a text.
7. **The lexer reads one file** (`tokenize file path text`), so the phase "tokenize" of `--timings`
   is now inside "load source and imports"; the cases of `run-parse-time.sh` that measured the
   lexer measure that phase.

## Consequences
- What a file sees depends on its own lines and on the modules it names, never on the order of the
  imports. What a module offers is the names of those of its files that the program reads (ADR-0026
  point 1, as since 1.1.13), so a module of several files is imported by its entry file.
- The marker lines go from the loader, the lexer and the module pass; the cutting of bundles of
  1.1.39 (`cut held files`, `without held files`, `held file keys`) goes; so do the stack of
  modules (`cur mod of stack`, `pop mod stack`, `record file key`), the renames (`__ren__:`) and the
  readers of import lines inside the pass. Only the reader of `-- RIDGUNLIB1` knows the old markers.
- The key of the cache of executables is the text of every file of the graph, in order, with its
  module and whether a library brought it, not its path: the executable does not hold the folder,
  and a path in the key made a program built from another folder miss the cache (ADR-0015 recorded
  the same fault for a name; FINDINGS A133).
- A module of the project comes before any package (FR-COMP-028 point 4), whatever the order of the
  lines and of the files: the loader reads the project first, looking for its imports in the project
  only; then an import of the project that no file of it has is the module of that name when the
  project declares one (by a key or by a `module ::` line), else it is looked for in the packages;
  the files are then put in the order of the graph (FINDINGS A132).
- A part of a module of several files (ADR-0026, option A) writes the imports it uses. The compiler's
  own parts do already (`fuse/*.ridgun`, `infer/*.ridgun`).
- Programs: a file that called a name only another file of its module imports stops building, with
  "is in a module this one does not import", unless a tier below has a name of those words: then the
  prelude or a built-in answers, with no error (a library's `list len` imported by another file of the
  module gives way to the prelude's). This is the cost of the rule of Scala; the imports a file uses
  are written in it. A `module ::` line of several words declares a submodule.
- FR-COMP-012 point 3 (tier 3 was "transitive imports") and ADR-0031 rule 1 (the same) say what
  FR-COMP-032 point 1 says since 1.0.41: only what a module offers with `export` passes on.

## How it is checked
Cases first, in `tests/runtime/run-modules.sh`: RG-120 as reported (both files build and
`ends here` is the one of the file's own import); a file of a module that calls a name only another
file of its module imports (does not build); a submodule declared by a line of two words (its own
names, its import by its words, its name in a message, not its parent); the declarations before the
first `module ::` line (the root's) and an import written there (it holds in the whole file); a
declared module not named by the base name of its file; `export` of a spec; a module whose name is
not words (a syntax error at its place); a bundle of `-- RIDGUNLIB1` and one of `-- RIDGUNLIB2`
read by the same program; the three cases of RG-132. Every module case gives what it gave, and
measure 15 of `run-parse-time.sh` stays linear.

## Order of the work
The compiler builds itself, so each step is built by the compiler of the step before.
1. The loader builds the graph; each file is parsed alone; the scope of rule 5. The marker lines go
   from the loader and the parser; the lexer reads one file at a time.
2. The writer of bundles writes `-- RIDGUNLIB2`; the reader reads both.

## Progress
- 2026-12-12, 1.1.68 (FINDINGS A180, A181; Solstice RG-139, RG-140): two places did not do what points 1 and 2 say. The writer of a bundle took the files in the order of the graph, so the own file came last and an app saw the module of the file stored first; it writes the file built first now (`own file first`). A file found by an import looked for its imports from the folder of its importer joined with the folders of its spec; it looks from the folder of its own path now (`file folder`). Every path the loader finds is written once (`try read candidate` gives `normal path`). Five cases in `tests/runtime/run-modules.sh`, all failing on 1.1.67.
- 2026-12-11, 1.1.42: a file of a bundle is the file of the project that built the bundle (ADR-0030
  point 6 amended, FINDINGS A134), so point 1, a file is read once, holds for a package with its
  bundle in `target/bundles/` and its sources in its folder.
- 2026-12-11, 1.1.41: the earlier decisions above, read and kept; a file cut into sections at its
  `module ::` lines, with the imports written before the first one holding in the whole file
  (A127); the file of the program is the root; a declared module is named by its name only (A129);
  a `module ::` line of several words declares a submodule, known as `pub/internals` (A130).
- 2026-12-11, 1.1.40: steps 1 and 2 in code (`load program`, `graph program placed`, `Scope`,
  `bundle v2 text`, `bundle v1 files`, `tokenize file`); cases in `tests/runtime/run-modules.sh`.
