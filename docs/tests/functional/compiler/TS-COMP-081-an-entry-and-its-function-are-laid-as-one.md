---
id: TS-COMP-081
title: An entry and the function that knows what it asked are laid as one
level: unit
covers: [FR-COMP-047]
status: automated
automated_in:
  - src/test/ridgun/test together.ridgun
  - tests/cases/functions/rounds_that_call_each_other_last_keep_the_stack_flat.ridgun
---
# TS-COMP-081 — An entry and the function that knows what it asked are laid as one

Stage 8 makes a function that asks a fact and another that knows it. When one call alone comes to the second, and the first does nothing else in the program, the two are one function of L (07, stage 9; back/lir/together).

## Steps / inputs
| Part | Input | What it checks |
|---|---|---|
| result | one called with a round and two returns; one whose result nobody reads; one called in the last place | Its statements stand at the call, with slots and labels of their own; each return sets the slot of the result and leaves; under a last call each return stays one. |
| errors | the functions joined, given to the verifier of L | Nothing is said. |
| targets | the same with the homes of a generator with registers and of one with none | Nothing is said. |
| neighbours | the one called ends in a last call of a third | It is called, and its result is that of the call; under a last call it stays a last call. |
| neighbours | an entry called from two places | Joined once. |
| neighbours | one that two entries call; a root; one that calls itself and not last; one that knows nothing; an entry that calls more, or a value; one that knows, called by one that knows | Each stays a function. |
| memory, speed | two functions that call each other last tens of millions of times, one of them a round over a list or a tensor | The result, and at most 16 MB. |

## Expected results (map to acceptance criteria)
- FR-COMP-047 AC-1, the stack of calls in the last place → the case.
- FR-COMP-047 point 11, the size of what is built → the units, and the size of the compiler in the gate.

## Not covered here
- That a round takes the items of its list: TS-COMP-079.
