---
id: ADR-0027
title: The files of the compiler become ordinary modules; the fixed list of compiler modules ends
status: accepted
date: 2026-12-07
supersedes: []
affects:
  - FR-COMP-012
  - FR-TOOL-005
  - ADR-0026
  - src/main/ridgun/lib/front/read/parser.ridgun
  - every file of src/main/ridgun/lib/ that is in the fixed list
---
# ADR-0027 — The files of the compiler become ordinary modules; the fixed list ends

## Context
`parser.ridgun` has a fixed list of names, `is core compiler mod`: `ast`, `lexer`, `parser`,
`analyzer`, `typecheck`, `compiler`, `elf64`, `x86_64`, `arm64`, `llvm`, `macho64`, `pe64`,
`wasm32`, `wasm`, `wasmrt`, `formatter`, `structure` and `prelude`. A file with one of these
names is not a module: its text is put into the root of the program, without markers, at its
first import. So all those files share one namespace. Other files of the compiler are ordinary
modules already: `names`, `alternatives`, `timing`, `x86rt`, `x86flat`, `llvminl`, and `fuse`
since 1.1.18.

The list is read in nine functions of `parser.ridgun` (reading a module, the library scan, the
messages of hidden imports, the import of a module, its alias). Using modules inside the
compiler has needed two special cases of it so far, and lacks one thing:
1. 1.1.15: an ordinary module that imports a module of the list saw nothing of it; the import
   now records the root (`__app__`).
2. 1.1.19 (FINDINGS A53): the text of a module of the list, first imported inside an ordinary
   module, became part of that module; it now comes inside a frame of the root
   (`@__rg_root_enter__`), and the import is recorded.
3. A module of the list has no name of its own: `compiler.area`, or `import compiler as c`
   with `c.area`, does not resolve (checked on 2026-12-07 with the 1.1.19 candidate).

And it reaches every program, not only the compiler: the list is matched by the name of the
file. A program with its own `parser.ridgun` or `ast.ridgun` gets it read into its root, with
the special cases above (a case of `tests/runtime/run-modules.sh` since 1.1.15 shows it with a
file named `ast.ridgun`).

The language already has what the compiler needs: modules, folders with an entry file
(FR-COMP-012 AC-8), imports in both directions (ADR-0026, context point 4).

## Options considered
1. **Keep the list and its special cases.** No work now. Each new use of modules inside the
   compiler finds the next special case (three so far), and programs keep losing those names.
2. **Keep the list, but match it only for the files of the compiler** (by their path, or with a
   reserved prefix such as `ridgunc.parser`). Programs get their names back. The compiler keeps
   one namespace with no boundaries, and the special cases of 1.1.15 and 1.1.19 stay.
3. **End the list: every file of the compiler is an ordinary module** that imports the modules
   whose names it uses. The special cases go away, every program may name a module `parser`,
   `compiler.area` works, and the boundaries between the files of the compiler are checked.
   It touches every file of the compiler at once, and the name resolution of a program with
   about 25 modules instead of one root may cost time (not measured yet).

## Decision
Option 3. `prelude` stays special: it is not a file of the compiler but the text every program
gets, already read inside its own markers.

## Order of the work
The compiler builds itself, so each step must build with the compiler installed by the step
before (ADR-0026).
1. **Measure what each file uses.** A trial compiler built without the list (in the cache, not
   installed) is given the sources of the compiler. Each "'x' is in a module this one does not
   import" it prints names an import that a file is missing. The compiler itself gives the
   list, from its own name resolution, not from a match of names in the text.
2. **Add those imports** to the files of the compiler. With the list they change nothing: since
   1.1.15 an import of a module of the list records the root. One version, with its gate.
3. **Remove the list**, with the special cases of 1.1.15 and 1.1.19, and the `module :: root`
   lines of `pe64.ridgun` and `macho64.ridgun` (they mean "the root", which is no longer where
   those files are). The time and memory of the build of the compiler are measured against the
   version before; a growth over 10 % stops the step and is looked at first. One version.
4. FR-COMP-012 says that no name of a file is special; FR-TOOL-005 loses its note about the
   list; ADR-0026 loses the step "the import of compiler modules" as a special case.

## Consequences
- FINDINGS A53 is closed by removing what it patched, not by the patch of 1.1.19.
- A program may have its own `parser`, `ast` or `compiler` module.
- A file of the compiler that uses a name of another file without importing it no longer
  builds: the boundaries ADR-0026 wants are checked.
- Not decided here: FINDINGS A54 (whether a module is read depends on the order of the
  imports). It is about every module, not about the list, and it is fixed on its own.

## Progress
- Step 1 (2026-12-07): a trial compiler without the list built the sources of the compiler and
  named two missing imports: `fuse/check.ridgun` uses names of `typecheck`, `fuse/lower.ridgun`
  names of `compiler`. Every other file already imports what it uses. Without the list the build
  of the compiler took about 15 % longer; the cause was the layout pass of the lexer (FINDINGS
  B27), whose time depended on the order of the text; fixed in 1.1.20.
- Step 2 (1.1.22): the two imports are added.
- Step 3 (1.1.23): the list is gone. `is prelude spec` replaces it where `prelude` must still read
  nothing; the special cases of 1.1.15 (an import records the root) and 1.1.19 (the frame of the
  root, `@__rg_root_enter__`) are removed, and so are the `module :: root` lines of `pe64.ridgun`
  and `macho64.ridgun`. Measured on 2026-12-08 against 1.1.22, each compiler building the
  sources of its own version (`--timings`): 19.7 s and 19.8 s in all (+0.6 %); the phase `parse`
  3.43 s and 3.67 s (+7 %), the others within the noise; peak memory 979 MB both. Two builds
  each without `--timings`: 19.0 s and 18.8 s against 22.1 s and 19.2 s (the 22.1 s did not come
  back). Under the bound of 10 %, so the step went on.
- Step 4 (1.1.23, docs): FR-COMP-012 AC-7 and AC-9, FR-TOOL-005, ADR-0026, FINDINGS A53 (closed by
  the removal), parser.md, structure.md, fuse.md, pe64.md, macho64.md; TASK-0094 (a registry of the
  list's reserved names) is superseded.
