---
id: TS-COMP-080
title: Slots that share a number are proved apart
level: unit
covers: [FR-COMP-047]
status: automated
automated_in:
  - src/test/ridgun/test sharing.ridgun
---
# TS-COMP-080 — Slots that share a number are proved apart

The pass that gives slots their homes gives one word of the frame, or one slot of a tool, to several slots. A verifier that reads only the statements and the numbers says when a slot could be written over while its value is still to be read (back/lir/sharing). What it finds is a fault of the build with every generator.

## Steps / inputs
| Part | Input | What it checks |
|---|---|---|
| result | two slots under one number: one after another, in the two arms of a choice, inside one round, after a repeat, a sum made in the place of what it adds | Nothing is said. |
| errors | one read after the other took its number; one carried round a repeat, or round two, that gives its number away; one read after a repeat that writes over it; two parameters under one number | Each is said, with both slots. |
| neighbours | a slot made in an outer repeat and read in an inner one, with the number asked for inside the inner one and after it | Refused inside, taken after. |
| targets | what the pass gives twelve values of a round, with registers and with none | Nothing is said. |
| errors | a function that holds statements that say what is wrong with it | Each is told, wherever it stands. |

## Expected results (map to acceptance criteria)
- FR-COMP-047 point 11, the frame shared with no table of pairs and no set of slots alive → all rows.

## Not covered here
- Two slots made one by a move (`move joined`): the function is walked as it is once they are.
- A register, or a word a call saves in: `test homes.ridgun` (TS-COMP-074).
