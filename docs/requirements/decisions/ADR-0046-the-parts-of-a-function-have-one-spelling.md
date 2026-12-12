---
id: ADR-0046
title: The functions the compiler writes for a declaration are its parts, with one spelling
status: accepted
date: 2026-12-13
affects:
  - src/main/ridgun/lib/common/ast.ridgun (`RFnPart`, `RFnRole`, `part name`, `fn role`, `is written beside`)
  - src/main/ridgun/lib/front/read/parser.ridgun (the words of the expansion of `arch ::` and `idem ::`)
  - src/main/ridgun/lib/front/meaning/resolve.ridgun (`marker words set`, `word in set`)
  - src/main/ridgun/lib/front/check/typecheck.ridgun (`function words`, `role words`, the idem markers)
  - src/main/ridgun/lib/back/gen/cpuops.ridgun (`idem names`, `cpu operation names`, `is cpu part`, the portable copy)
  - src/main/ridgun/lib/middle/lower/compiler.ridgun (the idem body, `info copies`)
  - src/main/ridgun/lib/back/out/emit.ridgun (`cpu variant name`), src/main/ridgun/lib/tools/buildfile.ridgun (`is expanded declaration`)
  - FINDINGS E36
---
# ADR-0046 — The parts of a function have one spelling

## Context
- For a declaration `f` the compiler writes other functions: the variant k of an `arch ::` function, the marker of a processor operation (the number of its variants), the marker of an `idem ::` function, the body of an idem function as written and the portable definition of a processor operation.
- A library keeps its functions by name, and the link from each of them to `f` was only in its name: `f_cpuvariant_v<k>`, `f_cpuvariant_v0`, `f_idemmark_v0`, `f_idembody`, `f_cpuportable`.
- Up to 1.1.68 eight places wrote or cut those names, each with its own suffix and its own offsets (12, 13 and 14 characters): the parser, resolve, typecheck (three times), cpuops (four times), the lowering, emit and the build file.

## Options
1. A field of the function (`FnDef`) with its part, and a library format that keeps it. The link is data everywhere, but `FnDef` is matched in 126 places and the format of `.ridgunlib` would change; no reader needs more than the name gives.
2. One owner of the spelling: a type of the part (`RFnPart`), one function that writes the name (`part name`) and one that reads it (`fn role`), as a linker spells and reads a mangled name. Every reader matches the part by its kind.
3. A spelling no program can write (a character the lexer never puts in a word). It closes the case of a program that writes the same words (below), but the names reach the symbols of every back end (ELF, Mach-O, PE, wasm, LLVM IR), and which characters each of them takes as they are was not checked.

## Decision
Option 2. `type RFnPart = PartVariant Int | PartCpuMarker | PartIdemMarker | PartIdemBody | PartCpuPortable` and `type RFnRole = RoleOwn String | RoleOf String RFnPart`, in common/ast.ridgun. The words `cpuvariant` and `idemmark` are written once (`cpu variant word`, `idem marker word`) and the parser, resolve and the readers take them from there. No other file writes or cuts the spelling.

## Consequences
- The spelling stays what it was, so the libraries (kept as source and expanded by the compiler that builds them) and the messages do not change.
- An error in a part is said in its function (`role words`): `variant k of the function 'f'`, or `function 'f'`.
- Still open (FINDINGS E36): a program can write the words of a part (`fn :: f cpuvariant v1 ...`) and its function has the name of the part. Option 3, or words the lexer refuses with an error that has its place, closes it; it needs the check of option 3 first.
