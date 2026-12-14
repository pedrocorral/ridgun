---
id: TS-COMP-051
title: The verifier of the native program refuses a name the lowering did not record, and the build stops with an internal error
level: functional
covers: [FR-COMP-047]
status: automated
automated_in:
  - src/test/ridgun/test native verifier.ridgun
  - tests/runtime/run-native.sh
---
# TS-COMP-051 — The verifier of the native program

Step 0.2b of `docs/compiler/design/08-migration.md` (TASK-0169): no stage prints or exits; the
lowering records the faults it sees, and the verifier of its program (02: a verifier for each stage)
finds a slot, function, text or field the lowering did not record. The driver says them as internal
errors and stops with status 70.

## Preconditions / fixtures
- `bin/ridgunc`; run `sh tests/runtime/run-native.sh` from the repository root (the gate runs it as
  the group `native`).

## Expected results (map to acceptance criteria)
| AC | Aspect | Check | Expected |
|---|---|---|---|
| AC-1 | result | a function whose operands are all held, a negative immediate among them | no fault |
| AC-2 | errors | a function, a local, a text and a field of -1, each alone | one fault each |
| AC-3 | errors | a fault at the third instruction of `f` | the text names `f` and instruction 2 |
| AC-4 | errors | two functions, each with one fault | two faults, in the order of the functions |
| AC-5 | neighbours | the lowering of a source with a constructor, texts, calls and matches, on x86_64-linux | no fault recorded, none found |
| AC-5b | neighbours | the lowering of an unchecked source that calls a function it does not have | a fault reaches the caller (up to 1.1.68.26: the process ended with status 70) |
| AC-9 | errors | a jump to a label of another function; a call of a number no function has; a label defined twice; two functions of one number; a function the compiler adds missing | one fault each, naming what |
| AC-10 | errors | `sys os`, `sys arch` and a call of the runtime in a program for a back end | one fault each; none after `on target` for x86_64-linux |
| AC-6 | targets | the unit checks | pass on x86_64-linux (LLVM) and x86_64-elf (the pure encoder) |
| AC-7 | speed | `on target` and the verifier over 200 000 and 400 000 functions, every other one with `sys os` | 400 000 less than 3 times 200 000, plus 300 ms |
| AC-8 | memory | peak resident memory at n, 2n and 3n | the peak at n, 2n and 3n grows by two steps, the second under 1.2 times the first and the first at least 4 096 KB (growth.sh), n = 200 000 |

Not covered here: a fault the lowering records in its state (`nc fault`) for a real program, which
only a fault of the compiler makes (no source reaches it); that a slot is below the slots of its
function; that an operand that is a count or a code is in range.
