---
id: TS-COMP-004
title: A native build goes through the driver, which alone reads the environment and writes files
level: functional
covers: [FR-COMP-004, FR-COMP-043]
status: automated
automated_in:
  - src/test/ridgun/test driver.ridgun
  - tests/runtime/run-driver.sh
---
# TS-COMP-004 — A native build goes through the driver

## Preconditions / fixtures
- `bin/ridgunc`; run with `sh tests/runtime/run-driver.sh` (the gate runs it, group `driver`).

## Steps / inputs
- The unit checks of `driver/` (`src/test/ridgun/test driver.ridgun`), built for LLVM and for the
  pure x86-64 encoder.
- A program of two functions built through the driver; the same with `RIDGUN_KEEP_IR`, with
  `RIDGUN_RUNTIME=old`, as a library bundle, twice through the cache; an unknown target; a program
  without `main`.

## Expected results (map to acceptance criteria)
- FR-COMP-004 (an executable for x86-64 Linux) → the program prints 42 on `x86_64-linux` (LLVM) and on
  `x86_64-elf` (the pure encoder); the unit checks pass on both.
- FR-COMP-043 (a program builds where LLVM is not installed) → the pure encoder path is the one the
  driver takes without the tools (`build x8664 without llvm`); `x86_64-elf` exercises its writer.
- The options of a build are read once and passed as values (01 S2): `ir in one file`, `ir runtime
  on`, `cache dir asked` in the unit checks; `RIDGUN_KEEP_IR` keeps the IR as one file; `RIDGUN_RUNTIME=old`
  gives another file that prints the same.
- The cache of executables: the same build has the same name, and every part of the key (source,
  compiler, target, runtime, tools) changes it; a second build is the file the first kept, in under
  half its time; nothing is kept without a name or for a failed build.
- The IR of the LLVM back end is a value: a small program is one text; a large one is `partdata`,
  `part0` … and `inl.ll`; the driver writes each where the build script reads it.
- Errors: an unknown target and a program without `main` stop the build with their message, and
  write no file.
- Memory: the build of the unit checks stays under 1.25 GB of peak resident memory.

## Not covered
- The run of `opt`/`llc` on the parts of a large program (3 MB of IR or more): the build script is the
  same as before and the gate builds the compiler itself, which takes that path.
- A host without LLVM: the gate runs where the tools are installed.
