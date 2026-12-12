---
id: ADR-0026
title: A large module becomes a folder of files; a part with a small interface becomes a submodule
status: accepted
date: 2026-12-07
supersedes: []
affects:
  - FR-COMP-012
  - FR-TOOL-005
  - src/main/ridgun/lib/front/read/parser.ridgun
  - src/main/ridgun/lib/middle/lower/compiler.ridgun
  - src/main/ridgun/lib/front/check/typecheck.ridgun
---
# ADR-0026 — A large module becomes a folder of files; a part with a small interface becomes a submodule

## Context
Three files hold most of the compiler: `parser.ridgun` (10 524 lines), `compiler.ridgun`
(8 319) and `typecheck.ridgun` (3 555). They are hard to read, and nothing stops a function in
one part from calling any function in another part.

Why nothing stops it: the modules of the compiler are in a fixed list (`is core compiler mod`,
18 names, in `parser.ridgun`). The text of a module in that list is put into the program
without module markers, so every name of every compiler module is global. The compiler has no
module boundaries inside itself.

Some parts of these files have little to do with the file they are in. Measured on the
call graph of 1.1.13 (4 394 functions, 9 801 calls; names matched in the text, so a few
common words add some noise):

| Part | Functions | Lines | Called from outside (interface) | Uses from outside |
|---|---|---|---|---|
| `fuse` (fused loops) in `parser.ridgun` | 223 | 1 062 | 12 | 20: AST traversal, prelude, 5 parser helpers |
| `fuse` in parser, typecheck and compiler together | 291 | 1 476 | 25 | 27 |
| `cpu` (processor operations, `arch ::`) in `compiler.ridgun` | 247 | 1 284 | 17 | 12: AST traversal, prelude |
| `prr` (the prelude text) in `parser.ridgun` | 32 | 127 | 4 | 7: the `prb` group |

In each part about one function in twenty is called from outside. That is the shape of a deep
module: a small interface over a large body (J. Ousterhout, *A Philosophy of Software Design*,
2018). Each part holds one design decision that can change on its own (D. Parnas, "On the
criteria to be used in decomposing systems into modules", 1972).

What the language already offers (FR-COMP-012). Each point was checked with a program on
2026-12-07 (1.1.13):
1. **A module in several files.** Files that start with the same `module :: p` share one
   namespace. Importing one of them does not bring the others: an entry file `p/mod.ridgun`
   that imports `p.one` and `p.two` makes `import p` bring all of them.
2. **Folders.** `import p.fuse` reads `p/fuse.ridgun`. The module is named after the file
   (`fuse`): `fz`, `fuse.fz` and `import p.fuse as pf` with `pf.fz` all work. Two files with
   the same stem in different folders both load.
3. **Paths are read from the program's folder**, not from the folder of the importing file:
   inside `r/mod.ridgun`, `import one` does not find `r/one.ridgun`, while `import r.one` does.
4. **Two modules may import each other** (`a` imports `b` and `b` imports `a`; the program runs).
5. **An ordinary module that imports a compiler module does not see its names.** In a program
   with a file named `ast.ridgun` (a name in the fixed list), a module `sub/fz.ridgun` with
   `import ast` cannot call a function of `ast`: "'helper' is in a module this one does not
   import". The other way works: a compiler module calls the functions of `sub.fz`.
6. `ridgunc struct` refuses a file with `module ::` (FR-TOOL-005).

## Options considered
1. **Keep the files as they are.** No work. The files keep growing, and nothing shows or
   checks the parts.
2. **Cut by size** (for example every 2 000 lines). Easy to state, but a cut by size splits
   parts that belong together and joins parts that do not. Size says when to look, not where
   to cut.
3. **Only A: a module in several files** (`parser/fuse.ridgun` with `module :: parser`).
   Cheap and safe, since no caller changes. But every name stays visible everywhere, so it
   only makes the files shorter: no boundary is checked.
4. **Only B: every part a submodule with its own imports.** Every boundary is checked. But
   parts that call each other in both directions many times (the core of the parser, for
   example) would need many imports and would gain little from them.
5. **A by default, and B for a part whose measures show it is isolated.**

## Decision
Option 5. (Since ADR-0036, 1.1.40, each file of a module writes the imports it uses: an import holds
in the file where it is written.)
- **By default (A):** a large module becomes a folder. Its files are cut by topic, each with
  the module's own `module ::` line, and an entry file `<module>/mod.ridgun` imports the
  others. Callers keep `import <module>`.
- **A part becomes a submodule (B)** with its own name and `import <module>.<part>` when all
  three hold:
  1. it holds one design decision (fused loops, processor operations, the prelude text,
     finding modules on disk);
  2. its interface is small: at most one function in ten is called from outside the part;
  3. what it uses from outside is a few functions of other modules (AST traversal, prelude,
     a few helpers), not the inside of the module it leaves.

  A part that fails one of these stays in its module, as a file of option A.
- **The same rule applies inside a group.** Grouping is by one criterion at a time: first by
  what the functions do (a feature), then, when a group is still large, by a second criterion.
  `fuse` is one feature spread over three phases (parsing, type checking, lowering), so it
  becomes one submodule whose files follow the phases:
  ```
  lib/fuse/mod.ridgun      entry file: imports the four parts
  lib/fuse/code.ridgun     module :: fuse   (from ast.ridgun today: the text of a fused loop, which every phase reads)
  lib/fuse/parse.ridgun    module :: fuse   (from parser.ridgun today)
  lib/fuse/check.ridgun    module :: fuse   (from typecheck.ridgun today)
  lib/fuse/lower.ridgun    module :: fuse   (from compiler.ridgun today)
  ```
  Seen from outside it is one submodule (`import fuse`, interface 25). Inside it is option A.
  Not chosen: three submodules by phase (`parser/fuse`, `typecheck/fuse`, `compiler/fuse`).
  That would keep the knowledge of fused loops in three modules, as today, and the measures
  show one feature: the three parts together have an interface of 25 and use 27 functions
  from outside.
- **The bound of one function in ten is a calibration, not a principle.** It comes from the
  three parts measured above (about one in twenty each). It is checked again with the first
  cuts and changed here if they show it is wrong.
- **The cut is measured, not guessed.** For each proposed part, the measures are: functions,
  lines, interface, calls in and out, and the modules it uses. Helpers that only the part
  calls move with it. `ridgunc struct` gives these measures (a new report, FR-TOOL-005),
  because it already builds the call graph. The script used for the table above was a
  one-off check and is not kept.
- **Size only starts a review.** A file over about 2 000 lines is measured. A file that is
  large and cohesive stays whole.

## What must change first
1. **Point 5 above.** An ordinary module that imports a compiler module gets that module's
   names, as from any other import. Without this, `fuse` and `cpu` cannot become submodules:
   they use the AST traversal of `ast`. This is the smallest change. The general one, ending
   the fixed list so that the compiler's files are ordinary modules with their own imports,
   is the direction, and it is recorded here as that. It is not done in the same step,
   because it touches every file of the compiler at once.
2. **`ridgunc struct` accepts a module in several files** and orders each file of the folder
   (it refuses `module ::` today), and it gives the measures of a part.
3. **Submodule names are unique in the compiler.** A stem may appear twice (point 2 of the
   context), but the qualified name `fuse.f` would then be ambiguous.
4. **A module that is a folder is found where a module file is** (found on 2026-12-07, when
   step 3 was first tried). The compiler finds `lib/names.ridgun` from its program in
   `ridgunc/` (through `pdir/../lib`), but it looked for the entry file `m/mod.ridgun` only
   next to the program, so `import fuse` did not find `lib/fuse/mod.ridgun`. Since 1.1.17 every
   place where a module file is looked for is also looked at for `m/mod` (FR-COMP-012 AC-8).
   It is its own version, installed before step 3, by the rule of the order below.

## Order of the work
Each step is its own version, with its gate. **Each step must build with the compiler installed
by the step before** (the compiler builds itself): no step uses a feature of the language
that the installed compiler does not have yet. So the change to imports (step 1) is installed
before any part of the compiler becomes a submodule that needs it.
1. The change to imports of compiler modules (point 1 above), with its cases.
2. The measures and the folders in `ridgunc struct` (point 2 above).
3. `fuse` becomes a submodule. It is the largest part with the smallest interface, and it is
   spread over three files today: the parts in parser, typecheck and compiler become one
   module in a folder, one file for each phase, and one for the text of a fused loop that every
   phase reads (291 functions, interface 25).
4. `cpu` becomes a submodule (247 functions, interface 17).
5. The rest of `parser.ridgun` becomes a folder (A), cut by topic and checked by measure:
   the prelude text (`prr`, `prb`; a candidate for B), finding modules on disk, layout,
   lambdas.
6. `compiler.ridgun` and `typecheck.ridgun` the same way.

## Consequences
- Requirements to update: FR-COMP-012 (an import of a compiler module from an ordinary module;
  the entry file of a folder module), FR-TOOL-005 (modules in several files; the report of
  measures).
- Tests to update: cases of modules in folders, of a module in several files with its entry
  file, of an ordinary module importing a compiler module; `ridgunc struct` on a folder.
- Code to update: the import of compiler modules (`parser.ridgun`: `add mod import`, `append
  own rg local`), `structure.ridgun`, then the files of the compiler, one part at a time.
- The tables of `docs/compiler/` follow the files: one document for each new file or submodule.
- Not decided here: when to end the fixed list of compiler modules (decided in ADR-0027, done in 1.1.23). That gets its own ADR once
  the first submodules show what it costs.

## Progress
- Step 1: 1.1.15. Step 2: 1.1.16. The folder entry (point 4 of "What must change first"): 1.1.17.
- Step 3: 1.1.18. `lib/fuse/` holds 291 functions in five files (`docs/compiler/fuse.md`); the
  interface is 25, as measured before the move. Found while doing it: an ordinary module that
  imports `compiler` breaks the build of the compiler (FINDINGS A53, open), so the files of
  `fuse` import only `ast`, which is enough to see the root since 1.1.15.
- The fixed list ended in 1.1.23 (ADR-0027). Point 1 of "What must change first", the special
  case of 1.1.15 for an import of a compiler module, is gone with it: every file of the
  compiler is an ordinary module, and an import gives that module's names as any other import
  does. FINDINGS A53 is closed by that removal. `fuse/check.ridgun` imports `typecheck` and
  `fuse/lower.ridgun` imports `compiler` (1.1.22), not only `ast`.
