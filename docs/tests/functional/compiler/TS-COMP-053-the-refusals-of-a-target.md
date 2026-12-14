---
id: TS-COMP-053
title: What a program asks of a target that its back end cannot give is refused before any writer runs
level: functional
covers: [FR-COMP-047, FR-COMP-034]
status: automated
automated_in:
  - src/test/ridgun/test target refusals.ridgun
  - tests/runtime/run-target-refusals.sh
  - tests/runtime/run-cli.sh
---
# TS-COMP-053 — The refusals of a target

Step 0.2b of `docs/compiler/design/08-migration.md` (TASK-0169): no stage prints or exits. What a
program asks of a target that its back end cannot give (a target that needs page hashes; on ARM64,
an operation the runtime does not have, a function of more than 512 values, a branch that does not
reach) is one pure function, `target refusals` (back/out/emit). The driver says each refusal and
stops with status 1 before any writer runs.

## Preconditions / fixtures
- `bin/ridgunc`; run `sh tests/runtime/run-target-refusals.sh` from the repository root (the gate
  runs it as the group `target-refusals`).

## Expected results (map to acceptance criteria)
| AC | Aspect | Check | Expected |
|---|---|---|---|
| AC-1 | result | 100 functions of plain operations on arm64-linux and arm64-windows | no refusal |
| AC-2 | errors | two functions of 600 and 700 values on arm64-linux | two refusals, each naming its function and the limit 512, in their order |
| AC-3 | errors | a function that echoes twice, and a dispatcher the build adds that echoes | one refusal: echo, in the function, not for the dispatcher |
| AC-4 | errors | a conditional jump over 300 000 instructions | one refusal naming the function and the reach of 1 MB |
| AC-5 | neighbours | a function as long whose jump reaches | no refusal |
| AC-6 | targets | the programs of AC-2 to AC-4 for x86_64-linux and x86_64-elf | no refusal |
| AC-7 | targets | a program for x86_64-macos | one refusal, the page hashes, by the name the target was asked by |
| AC-8 | errors | `ridgunc build --so` of a function of 603 values for arm64-windows (run-cli.sh) | status 1, the refusal printed, no file written |
| AC-9 | speed | the refusals of 200 000 and 400 000 functions for arm64-linux | 400 000 less than 3 times 200 000, plus 300 ms (2 848 ms and 1 493 ms on 2026-12-13) |
| AC-10 | memory | peak resident memory at n, 2n and 3n | the peak at n, 2n and 3n grows by two steps, the second under 1.2 times the first and the first at least 4 096 KB (growth.sh), n = 200 000 |

Not covered here: a function that ends farther than a call reaches (128 MB), which needs a program
of that size; the page hashes of arm64-macos together with the ARM64 limits (each is checked alone).
