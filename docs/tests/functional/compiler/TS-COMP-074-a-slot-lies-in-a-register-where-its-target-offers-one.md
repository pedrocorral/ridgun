---
id: TS-COMP-074
title: A slot lies in a register where its target offers one
level: functional
covers: [FR-COMP-002, FR-COMP-043, FR-COMP-047]
status: automated
automated_in:
  - src/test/ridgun/test homes.ridgun
  - src/test/ridgun/test encoder.ridgun
  - tests/runtime/run-instruction-counts.sh
---
# TS-COMP-074 — A slot lies in a register where its target offers one

## What is checked
| Check | Where | What it asks |
|---|---|---|
| the home of a slot | `test homes` e1 to e4, e8, e9 | a slot read often across a call is in a register the call keeps; one whose life ends at the call is in any; Reals are in registers of Reals; with a register short, the slot read least is in the frame; a target that offers none gets words |
| moves joined | `test homes` e5 to e7 | a sum and a count down are done in their own slot; a value a later path still reads is not written over |
| the verifier | `test homes` e10 to e12 | two slots alive at once in one register, a slot alive across a call in a register the call changes, a register not offered and a slot with no home are said |
| moves done at once | `test homes` e13 to e15 | rings of registers are opened with one register to spare: the moves are done on a table of registers and compared |
| the bytes | `test encoder` e1 to e3, e11 to e17 | each form of an instruction, against the bytes `llvm-mc` gives |
| the cost of a turn | run-instruction-counts.sh | FR-COMP-002 AC-6: a character read and compared takes at most 20 instructions on every target |

Both units are built for LLVM and for the encoder, so the pass is run by the code it makes. The results of
programs are asked by every case of tests/cases, each built for `x86_64-elf` too.

## Not covered
- `wasm32` offers no register: the engine that runs the module gives them.
- The best homes for a function: the pass is one walk, and no check compares it with a better choice.
