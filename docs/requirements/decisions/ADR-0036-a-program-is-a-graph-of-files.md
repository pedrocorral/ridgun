---
id: ADR-0036
title: A program is a graph of files; an import holds in the file where it is written
status: accepted
date: 2026-12-11
supersedes: [ADR-0030 option 3 (the keys of a pasted text); the marker lines of ADR-0034]
affects:
  - src/main/ridgun/lib/parser.ridgun (the loader, `parse items loop`, the scope of a module)
  - src/main/ridgun/lib/lexer.ridgun (the marker lines; `tokenize file`)
  - src/main/ridgun/lib/typecheck.ridgun (`check strict files`)
  - src/main/ridgun/lib/compiler.ridgun (`emit rglib file`, the key of the cache of executables)
  - src/main/ridgun/ridgunc/main.ridgun (the commands that load a program)
  - FR-COMP-012 (point 1: the tiers), FR-COMP-032 (points 1 and 6), ADR-0026, ADR-0030, ADR-0031 (rule 1)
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
   file each one names (the order of ADR-0030 point 6 and FR-COMP-028, unchanged: a bundle beside,
   a module of the folder, a package; the folder a found file searches from is the one of
   `child pdir for spec`, as before), and reads that file unless it has it already. A file is known
   by its path, with `.` and `..` parts taken away. The files come out with the files they import
   before them, the prelude first. The places of a file are its path (the prelude: `<module prelude>`).
2. **A bundle is a folder held in one file.** `<dir>/<P>.ridgunlib` holds the files of `<dir>/<P>`
   (FR-COMP-029 point 2): each file it holds is the file of that path. A path is looked for in the
   bundles read so far, then on the disk. A bundle written by `ridgunc build --lib` (`-- RIDGUNLIB2`)
   holds each file of the library once, as written, the library's own file first: a line
   `-- FILE <path>`; for each import that names a file of the bundle, `-- IMPORT <spec>` and
   `-- AT <path>`; then `-- TEXT <n>` and the n bytes of the text. The length, not a closing line,
   ends a text, so no line of a text can be read as a line of the bundle. A bundle of
   `-- RIDGUNLIB1` (each imported file pasted inside its importer, an import written as a marker
   with the path of its file) is read into the same files, `@__rg_at__` giving each file back its
   own line numbers: the bundles built by 1.1.39 and before keep working.
3. **A file is parsed alone**, with its path for every place, its own import lines, and its module:
   the name of its `module ::` line, all its words joined as any name (`module :: pub internals` is
   `pub_internals`, the stem of its file), else its key (ADR-0030 point 1). A `module ::` line whose
   name is not words is a syntax error at its place. The scope of what the file declares is one
   value, `Scope module file from_a_library`, which the module pass carries in place of the stack
   of strings.
4. **A module is the files that declare its name** (ADR-0026 point 1). Its names are the names every
   one of those files defines. What it offers is its names and, with `export m`, the names of `m`,
   followed to their end (FR-COMP-032 point 2). An import of a file brings the module of that file.
5. **An import holds in the file where it is written** (decided by the user on 2026-12-11, as Scala
   does). A body sees, in this order: its locals; the names of its module; what the modules brought
   by the imports of its own file offer; the prelude; the built-ins (ADR-0033). The imports of the
   other files of its module are not seen, and neither are the imports of the modules it imports.
   A name two of the modules of one tier offer is an error (FR-COMP-032 point 4). So what a file can
   call is exactly what can clash in it. The imports are recorded under the file's path; an import
   whose last word is not its module's name (`import kit/server/srv` of `module :: kit`) also lets
   that word stand for the module in the file (`srv.serve`), as `import ... as` does.
   An import found nowhere is an error at its line, in the file that writes it, unless a module of
   that name is declared by a file of the program (a module of several files imported by its name).
6. **What a file is** travels with what comes from it: a function and a type keep the file they are
   written in (its scope) beside their module. "From a library" is a fact of the file (found by the
   route of a bundle or of a package, held by a bundle, or the prelude), not of a place in a text.
7. **The lexer reads one file** (`tokenize file path text`), so the phase "tokenize" of `--timings`
   is now inside "load source and imports"; the cases of `run-parse-time.sh` that measured the
   lexer measure that phase.

## Consequences
- What a file sees depends on its own lines and on the modules it names, never on the order of the
  imports or on the files of other folders.
- The marker lines go from the loader, the lexer and the module pass; the cutting of bundles of
  1.1.39 (`cut held files`, `without held files`, `held file keys`) goes; so do the stack of
  modules (`cur mod of stack`, `pop mod stack`, `record file key`), the renames (`__ren__:`) and the
  readers of import lines inside the pass. Only the reader of `-- RIDGUNLIB1` knows the old markers.
- The key of the cache of executables is the text of every file of the graph with its path.
- A part of a module of several files (ADR-0026, option A) writes the imports it uses. The compiler's
  own parts do already (`fuse/*.ridgun`, `infer/*.ridgun`).
- Programs: a file that called a name only another file of its module imports stops building, with
  "is in a module this one does not import"; a module named with several words takes its whole name.
- FR-COMP-012 point 1 (tier 3 was "transitive imports") and ADR-0031 rule 1 (the same) say what
  FR-COMP-032 point 1 says since 1.0.41: only what a module offers with `export` passes on.

## How it is checked
Cases first, in `tests/runtime/run-modules.sh`: RG-120 as reported (both files build and
`ends here` is the one of the file's own import); a file of a module that calls a name only another
file of its module imports (does not build); a module named with two words; a module whose name is
not words (a syntax error at its place); a bundle of `-- RIDGUNLIB1` and one of `-- RIDGUNLIB2`
read by the same program; the three cases of RG-132. Every module case gives what it gave, and
measure 15 of `run-parse-time.sh` stays linear.

## Order of the work
The compiler builds itself, so each step is built by the compiler of the step before.
1. The loader builds the graph; each file is parsed alone; the scope of rule 5. The marker lines go
   from the loader and the parser; the lexer reads one file at a time.
2. The writer of bundles writes `-- RIDGUNLIB2`; the reader reads both.

## Progress
- 2026-12-11, 1.1.40: steps 1 and 2 in code (`load program`, `graph program placed`, `Scope`,
  `bundle v2 text`, `bundle v1 files`, `tokenize file`); cases in `tests/runtime/run-modules.sh`.
