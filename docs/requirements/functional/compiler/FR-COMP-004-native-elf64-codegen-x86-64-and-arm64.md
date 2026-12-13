---
id: FR-COMP-004
title: The compiler is pure Ridgun and writes native executables for x86-64 and ARM64 with no other compiler
status: implemented
priority: must
created: 2026-10-21
updated: 2026-12-13
depends_on:
  - FR-COMP-001
  - FR-COMP-002
  - FR-COMP-003
related:
  - ADR-0002
  - ADR-0048
  - ADR-0013
  - FR-COMP-011
  - FR-COMP-026
  - FR-COMP-043
  - FR-COMP-047
verified_by: [TS-COMP-011]
---
# FR-COMP-004 — Pure Ridgun, native executables, no other compiler

Until 2026-12-13 this text named the source files that did each part. It now says what is built and
what the build may use; which file does it is the design's matter (ADR-0048).

## Statement
1. **Pure Ridgun.** The compiler and `stable`, with every command they give, are written in
   Ridgun. The runtime of a program is written once, by hand, in LLVM IR (ADR-0013). Around them
   the repository holds shell scripts (they build the runtime and run the tests) and the
   JavaScript of the editor extensions; no build of a program reads them. The repository holds
   no source of Rust and no manifest of its tools, and no source of the compiler holds Rust text
   or runs `rustc`. The one source in C is the host on which the tests of the wasm32 target run
   a program (`tests/wasm/wasi-host.c`, FR-COMP-026); no build of the compiler or of a program
   reads it.
2. **No other compiler.** `ridgunc build` and `ridgunc run` write a standalone executable without
   running `rustc`, `clang` or `gcc`. There are two ways to make the machine code, and a program
   gives the same output built either way (FR-COMP-043 point 4):
   - the encoder of the target writes the whole file itself, with the runtime already compiled
     inside the compiler, and runs no compiler, assembler or linker; what it cannot build stops
     the build (FR-COMP-043 point 3). The build runs commands of the system (`sh`, `mkdir`, `cp`,
     `mv`, `find`, `du`, `cut`, `dirname`) only to keep its cache of executables;
   - the LLVM way writes LLVM IR and runs the tools of LLVM and the linker (ADR-0002).
   x86-64 takes the LLVM way when its tools are installed and its encoder when they are not
   (FR-COMP-043); ARM64 is written by its encoder.
3. **Targets.** Linux x86-64 and Linux ARM64 (Raspberry Pi 3, 4, 5) as ELF64 files; the header of
   each names its machine (`EM_X86_64 = 62`, `EM_AARCH64 = 183`).
4. **The whole language is machine code.** Every function and operator a program reaches, its
   patterns, guards, parallel lines, mutable names, tail calls and the handling of memory
   (FR-COMP-002) are instructions of the target in the file. So is everything the language provides
   at run time: numbers, texts, lists, tuples, records, tensors and their operations, the collection
   operators and their parallel forms, channels and agents, shared values, regions, and the calls of
   the system. The file needs no library beside it.
5. **Tail calls in constant memory.** A call in tail position (the last expression of a body, of a
   block, of a guard branch) runs in constant stack and memory for any number of rounds: a function
   that calls itself, a call of another function with all its arguments, and cycles of two or more
   functions. A function that gives `()` and ends in a call of another that gives `()` keeps that
   call last. The rule, with no limit, is FR-COMP-047 point 1.
   **Limits of the installed compiler**, which FR-COMP-047 removes: on LLVM a caller or callee of
   more than 8 parameters, and on the x86-64 encoder a callee of more than 32, gets a call and a
   return; the ARM64 encoder keeps one frame for each round between different functions.

## Rationale
Without a second compiler in the middle the project is one language, an executable is written in
milliseconds instead of half a minute, and a program is built for ARM64 from any machine.

## Acceptance Criteria
1. **AC-1 (no Rust, one C file)**: no `.rs` file and no `Cargo.toml` is in the repository; its only
   `.c` file is `tests/wasm/wasi-host.c`; no source under `src/` runs `rustc`, `clang` or `gcc`.
2. **AC-2 (builds itself)**: the installed compiler builds `ridgunc` and `stable` (stage 1), and
   stage 1 builds them again into the same files (stage 2), with no other compiler.
3. **AC-3 (the whole language)**: `stable check`, `stable test` (every suite under
   `src/test/ridgun/`) and `stable format` pass with 0 errors.
4. **AC-4 (targets)**: `ridgunc build` writes ELF64 files for x86-64 (`62`) and for ARM64 (`183`).
5. **AC-5 (tail calls between functions)**: `tests/cases/functions/mutual_tail_calls_3m.ridgun`
   (3 000 000 rounds between two functions, 3 000 000 between two functions that give `()`,
   1 000 000 turns of a ring of three) prints the expected output with a peak resident memory under
   64 MB, built the LLVM way and by the x86-64 encoder (`--target x86_64-elf`).
