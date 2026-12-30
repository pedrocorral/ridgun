---
id: FR-COMP-043
title: A program builds where LLVM is not installed, and the compiler says so
status: implemented
priority: must
created: 2026-12-08
updated: 2026-12-30
depends_on: []
related:
  - ADR-0032
  - FR-COMP-034
verified_by: [tests/cases/runtime/the_encoder_without_llvm_gives_the_output_of_llvm.ridgun]
---
# FR-COMP-043 — A program builds where LLVM is not installed

Terms used here:
- the *tools of LLVM* are the programs the build for x86-64 calls: `opt`, `llc`, `llvm-as`,
  `llvm-link` and the linker `ld`;
- the *x86-64 encoder* is the part of the compiler that writes x86-64 machine code and the ELF
  file itself, with no compiler, assembler or linker (FR-COMP-004 point 2).

## Statement
1. **A missing tool does not stop the build.** When one of the tools of LLVM is not there, the
   x86-64 encoder builds the program. The x86-64 encoder is kept for this (ADR-0032, "Not changed:
   the build without LLVM").
2. **The compiler says which tools are missing.** The build prints one note that names each missing
   tool and says that the program is built with the x86-64 encoder, without LLVM. It is never
   silent.
3. **What the encoder cannot build stops the build.** A program with processor operations
   (`arch ::`, FR-COMP-034) needs LLVM: without it the build stops, with a message that names the
   missing tools and says why. The encoder would pass those calls to the element-wise routine of
   the runtime, which gives wrong values, so it does not build them.
   **Not checked on the installed compiler** (1.1.68, 2026-12-13): the tools are looked up at
   fixed paths, so they cannot be hidden. What was checked: asked for by name
   (`--target x86_64-elf`), the encoder builds a program with `arch ::` and runs its portable
   definition with the right values (FR-COMP-034, deviations). So the reason given here may no
   longer hold.
4. **The same program gives the same output** with LLVM and with the x86-64 encoder.

## Acceptance Criteria
1. **AC-1**: with all the tools, `ridgunc build` uses LLVM and prints no note about them.
2. **AC-2**: with a tool missing, a program without processor operations builds, runs, and gives
   the output it gives with LLVM; the build prints "[ridgunc llvm] Note: not found: <tools>. The
   program is built with the x86-64 encoder of the compiler, without LLVM."
3. **AC-3**: with a tool missing, a program with `arch ::` builds: each processor operation takes
   its portable definition, and `ridgunc steps` names the missing tools and the operations left
   without their instruction (FR-COMP-047 point 9).
4. **AC-4**: every case of `tests/cases` that has no processor operation gives the same output on
   the `llvm` and the `x86_64-elf` backends of `tests/run.ridgun`.

## How it is checked
- AC-4: `tests/run.ridgun` runs each case on both backends (the case
  `runtime/the_encoder_without_llvm_gives_the_output_of_llvm` names it); the `x86_64-elf` backend
  is the x86-64 encoder (`--target x86_64-elf`).
- AC-1 to AC-3 have no automated case: the tools are looked up at fixed paths (`/usr/bin/opt`,
  …), so a case cannot hide them without changing the machine.

## History
- 2026-12-30, AC-3: a program with `arch ::` builds where LLVM is missing, with the portable
  definition of each operation. The refusal stopped a right program for a limit of the machine
  (FR-COMP-047 point 9). the owner: "Pues que lo escriba y BIEN escrito".
