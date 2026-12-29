---
id: TS-COMP-077
title: A generated file of the compiler is the one its source gives
level: functional
covers: [FR-COMP-047]
status: automated
automated_in:
  - tests/runtime/run-ratchets.sh
---
# TS-COMP-077 — A generated file is what its source gives

## What is checked
Three files of the compiler's sources are written by a script from another file: the prelude
(`front/meaning/prelude`), and the runtime for x86-64 and for wasm32 (`back/runtime/x86rt`,
`back/runtime/wasmrt`). Each script makes its file again with `--check` and compares; nothing in the
tree is written.

| What | How | Expected |
|---|---|---|
| each generated file | run-ratchets.sh, one line for each script | the bytes the script writes are those of the file |
| a file left behind | the same line | the line fails and names the script to run (FINDINGS E798) |
| the check itself | a copy of the prelude with one line more than its module, and the copy as it stands | the first is said, the second is not (FINDINGS E1034) |

## Why
A file left behind builds, and the compiler made of it holds another runtime than the IR says.
Not covered: another version of LLVM than the one the scripts name writes other bytes, so the line
then fails with nothing wrong in the sources.
