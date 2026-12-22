---
id: TS-COMP-072
title: Code, constants and data are three parts of an executable, each with its own rights, whichever way it is made
level: functional
covers: [FR-COMP-049]
status: automated
automated_in:
  - tests/runtime/run-memory-rights.sh
  - src/test/ridgun/test encoder.ridgun
---
# TS-COMP-072 — No memory of a built program is both written and run

`tests/runtime/run-memory-rights.sh` reads the parts of the files, and runs the programs that must stop. It is a
group of the gate.

| # | What is asked | Criterion |
|---|---|---|
| 1 | The compiler, `stable`, and one program of each group of cases built by LLVM and by the encoder of the compiler declare three loaded parts, code read and run, constants read, data read and written, no two on one page, and a stack that is not run | AC-1, AC-2 |
| 2 | A write of one byte to a constant stops the program there, with the message of a fault and a status that is not 0 | AC-3 |
| 3 | The same for a byte of the code; the same write to a word of data goes through, so it is the place that decides | AC-4 |
| 4 | The memory map of a running program with four threads has no line both written and run | AC-5 |
| 5 | A build prints nothing, and no option in the compiler silences the linker | AC-8 |
| 6 | The link of the compiler, alone: the parts of an image, their addresses, the zeros in the data, the headers of the file | point 8 (unit, `test encoder`) |

AC-6 and AC-7 are the groups of the gate: every case on every back end, and the bounds of `tests/cases/perf`.
