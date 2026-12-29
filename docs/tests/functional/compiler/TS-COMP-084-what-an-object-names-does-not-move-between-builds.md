---
id: TS-COMP-084
title: What an object names does not move from one build to the next
level: functional
covers: [FR-COMP-047]
status: automated
automated_in:
  - src/test/ridgun/test linked.ridgun
---
# TS-COMP-084 — What an object names does not move from one build to the next

An object is kept and linked again, so a name or a number in it must mean the same in the build that
made it and in the one that reads it. Each check gives the function a small program or a row made by hand
and compares what comes back.

## What is checked
| Aspect | Where | What it asks |
|---|---|---|
| result | the numbers of the names (back/lir/linked) | a function written before another moves its number in the rows and not its link number; a name made from another keeps its form; an entry of the pool is numbered by its content |
| neighbours | the same | two modules of one stem in two folders give one word two numbers; a text and a real of the same letters are two entries |
| errors | the same | a symbol with no row is said and is no key; two things of one link number are said at the second, and one thing met twice is not; a hash with a sign is kept to digits |
| result | what layout reads of a constructor (back/lir/described) | the constructors numbered in the order declared; the text of one with parts, of one with none, and none of one that is a word |
| result | the file of numbers of the runtime (back/lir/numbered) | one function for each number, and the one that writes the addresses |
| result, neighbours | what a program is reached from (middle/opt/roots) | the `main` of the entry; `main` of another module is no start |
| targets | tests/runtime/run-units.sh | the same checks built by LLVM and by the x86-64 encoder |

## Not covered
- Two builds on the disk: `tests/runtime/run-build-time.sh` and the fixed point of the gate ask that.
- A program with no `main`: nothing marks a function as exported today (FINDINGS E1011).
