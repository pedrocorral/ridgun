---
id: TS-COMP-086
title: A built program has the names of its functions and data in its file, whichever generator wrote it
level: functional
covers: [FR-COMP-047]
status: automated
automated_in:
  - tests/runtime/run-image-names.sh
---
# TS-COMP-086 — A program has its names in its file

FR-COMP-047 asks that a figure of speed or memory is measured. A tool that measures by function finds one by its name in the file of
the program, so the link writes them (FINDINGS E975).

## What is checked
| Aspect | What it asks |
|---|---|
| result | every function and datum of the runtime the program reaches is in the file, with the kind and the bytes the runtime gives it, and what it does not reach is not (FINDINGS E1143); the functions of the program are there |
| result | from the first function to the last, fewer than 128 bytes in a row are outside one; each name lies in its section |
| neighbours | no part the system loads reaches the names; the program cut before them says the same and ends the same |
| targets | x86_64-linux, by LLVM, and x86_64-elf, by the encoder |

## Not covered
- The functions of a program stand under the numbers they are linked by, not under the names of its source.
- A module of wasm32 is not asked for its names.
