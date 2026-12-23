---
id: ADR-0045
title: The compiler is laid out by phase, one folder for each phase
status: proposed
date: 2026-12-12
supersedes: []
affects:
  - ADR-0026
  - ADR-0027
  - src/main/ridgun/lib/
---
# ADR-0045 — The compiler is laid out by phase, one folder for each phase

## Context
The files of the compiler lay side by side in `lib/`. Two of them did most phases: `parser.ridgun`
(10 414 lines: reading, names, modules, the build file) and `compiler.ridgun` (8 175 lines: lowering,
moves, processor operations, emission). Nothing said which phase a file is, nor which phase may call which.

## Options
- Keep one folder and split by size (ADR-0026): smaller files, phases still mixed.
- One folder for each phase of a compiler, each file in the phase it does: a reader finds a phase by
  its folder, and a rule on imports can be checked. Chosen.

## Decision
`src/main/ridgun/lib/` has these folders, in the order of the phases:

| Folder | Phase | Files |
|---|---|---|
| `common/` | across all phases: tree, symbols, built-ins, target | ast, builtins, names, target, timing, version |
| `front/read/` | 1-2: text to tokens, tokens to tree | lexer, parser |
| `front/meaning/` | 3-4: names, scopes, modules, imports; sugar to the core | tree, desugar, resolve, modules, alternatives |
| `front/check/` | 5-6: types, cover of patterns, safety | typecheck, infer/, cover, analyzer |
| `middle/lower/` | 7: tree to the native IR | compiler |
| `middle/opt/` | 8: fused loops, moves instead of clones | fuse/, moves |
| `back/gen/` | 9-11: instructions of each machine | x86_64, x86flat, arm64, llvm, wasm32, wasm, cpuops |
| `back/out/` | 12-13: files of each system, emission | elf64, pe64, macho64, emit |
| `back/runtime/` | 13: the runtime linked in | rtentries, x86rt, wasmrt, llvminl |
| `tools/` | commands that are no phase | formatter, structure, buildfile |

Each file keeps `module :: <its file name>`; an import names the path (`import front.read.lexer`).

## Consequences
- Step 1 (1.1.68.1, corrected after bf3bc78): the text of the prelude (`prelude source`, a text of
  several lines) stays whole in `modules`; bf3bc78 had cut it at a heading inside it. The imports
  of the module files go to `modules`. A file that imported `parser` or `compiler` imports the part
  whose names it uses, and no other file gets a new import.
- Step 1: every file is in its folder; `parser.ridgun` gave `resolve`, `modules` and
  `buildfile`; `compiler.ridgun` gave `emit`, `cpuops` and `moves`. Imports between the parts go both
  ways for now (a cycle of imports is read once, ADR-0036).
- Still mixed, for the next steps: `parser` keeps the sugar (`normalize`, `lift lambdas`, the
  expansion of `arch ::`) and calls the fusion; `compiler` keeps inlining, `share cons` and the choice of
  the back end; `typecheck` builds the cover table and imports `fuse`; `llvm` imports `parser`.
- The rule to check, once those are moved: a folder imports only `common/` and the folders of earlier
  phases (front before middle before back; `tools/` may import any).
- Step 2, first part (2026-12-13, after 1.1.68.19; not built when written): the cycle `parser` ↔
  `resolve` ↔ `modules` is gone, by moves, and the cycle `modules` ↔ `buildfile` with it.
  - The facts read from the tree (arities, generic parameters, bound and free names) left the parser
    for `front/meaning/tree`; the rewrites (lambda lifting, alternatives on parameters as clauses,
    generic parameters collapsed) for `front/meaning/desugar`, after `tree` and before `resolve`.
    `normalize fns` stays in `resolve`: it also uses the reading of calls.
  - The words of a name (`ident …`, `mod key of`, `encode literal underscores`, `chars replaced`,
    `default if empty`) went to `common/names`; the declaration readers, the reading of `export` lines
    and the words of a name as a call reads them (`rd name words`, `rd spoken`) and `declaration tokens`
    to the parser; the paths of libraries to `modules`; the places of declarations and
    `parse items templated` to `resolve`; the report of `ridgunc steps` to the driver (`main.ridgun`).
  - One change of data, not a move: an `export` line is an item (`ItemExport scope m`), as `opaque type`
    already was; the module pass adds the exports to the table after all files are read
    (`items exports added`), so the parser holds no table of aliases and no longer carries one through
    every function of its loop. The result is the same table: an export reads only the imports of its
    own section, each section has its own key, and nothing reads the exports while the files are read.
    `export dir/"file"` now keeps the text as written, as `export "file"` does.
  - Why not one file `desugar` for both: `resolve`, `typecheck` and `compiler` need the facts and not
    the rewrites. Why not the facts in `common`: they read the tree of the parser (`RArityEntry`).
  - Measured by name (the functions and types each file uses of another): parser → resolve 0,
    parser → modules 0, resolve → modules 0 (the prelude functions, `list reverse` and the like, are
    in every program without an import). The parser imports nothing of `front/meaning`; `buildfile`
    imports only `common` and `front/read`. Unused imports removed: the back ends of `moves` and five of
    `compiler`.
  - Left for the next parts: `parser` → `fuse` and `typecheck` → `fuse` (front imports middle);
    `modules` → `fuse` (`normalize program` calls `fuse late fns`; `graph program placed` has five
    callers, so the call moves with the driver of ADR-0047 step 0); `modules` → `buildfile`.
- Step 2, second part (2026-12-13, 1.1.68.26; step 0.3 of `docs/compiler/design/08-migration.md`,
  TASK-0170): no folder imports one to its right, checked by the gate (`tests/runtime/run-imports.sh`; from 1.1.68.44 `ridgunc lint` over S, `tests/runtime/run-lint.sh`,
  TS-COMP-050), with the line of 02: `common`, `front/read`, `front/meaning`, `front/check`,
  `middle/lower`, `middle/opt`, `back/lir`, `back/runtime`, `back/gen`, `back/out`, `driver`;
  `tools/` imports `common`, `front/read` and `front/meaning`.
  - The fused loops have one file in the folder of each phase, each its own module:
    `front/read/fusetext` (was `fuse/code`), `front/meaning/fusing` (`fuse/parse`),
    `front/check/fusecheck` (`fuse/check`), `middle/lower/fuselower` (`fuse/lower`); the 13 functions
    of `fuse/parse` that the parser calls and that read the parser's shapes (`fuse operand`,
    `fuse index node`, `fuse scatter stmt` and what they call) are at the end of the parser. Why not
    keep the module `fuse` in `middle/opt`: every phase before it imported it, which is the import to
    the right the rule forbids. Why not `fuse/` in `front/`: `fuse/lower` builds native code and needs
    `compiler`. The step that decides a fusion in the design (stage 8 of 02) is new code of step 4;
    these files are deleted by steps 2 and 3 of 08. `middle/opt/` is empty until then.
  - `moves` (from `middle/opt`) and `cpuops` (from `back/gen`) are in `middle/lower`: both lower the
    program to native code and are called by `compiler`. `buildfile` (from `tools/`) is in `front/read`:
    it reads the build file and imports only `common` and `front/read`.
  - The native program (`RNativeInstr`, `RNativeFn`, `RNativeProg`, the numbers of the functions the
    compiler adds) left `back/out/elf64` for `middle/lower/native`, the stage that gives it; the words
    of the values and the codes of the runtime for `common/repr`, which the lowering and every back end
    read; the byte helpers of the encoders for `back/gen/asm`; `image text vaddr` for `common/target`;
    `check chmod status` for `driver/jobs`. The entries that write an ELF file of x86-64 or ARM64
    (`emit x8664 elf`, `emit arm64 elf`) came to `back/out/elf64` from the encoders, and the choice of
    the file for a format (`file for format`, `so for target`) to `back/out/emit`.
  - The checks that read the tokens of one file (integers out of range, unknown characters, the
    column rule, tensor element types, one-letter type parameters, `Option`) left `modules` for
    `front/read/tokencheck`: they are the reader's (04 stage 1). `back/runtime` imports `common`
    alone; its place in the line is the check's, and is open for the design owner (FINDINGS E61).
  - Cycles between files of one folder stay (`compiler` ↔ `moves`, `compiler` ↔ `cpuops`): step 0
    asks for none between folders, and step 4 replaces those files.
- Done in 1.1.68.175 (2026-12-23): the folders are those of `docs/compiler/design/02-architecture.md`, which took the
  place of the table above (ADR-0047): `common`, `front/read`, `front/meaning`, `front/check`, `middle/lower`,
  `middle/opt`, `back/runtime`, `back/lir`, `back/gen`, `back/out`, `driver` and `tools`. No folder imports one to its
  right and no module imports itself through others: `ridgunc lint`, rule S1, asks both in the gate. The files left
  mixed by steps 1 and 2 (`parser`, `compiler`, `typecheck`, `resolve`, the fused loops) are deleted.
