---
id: TS-COMP-073
title: A construct gives one result wherever its value comes from
level: functional
covers: [FR-COMP-047]
status: automated
automated_in:
  - tests/runtime/run-places.sh
---
# TS-COMP-073 — A construct gives one result wherever its value comes from

`tests/runtime/run-places.sh` holds two tables and makes every program from them. It is a group of the gate.

| Table | What a row is |
|---|---|
| the places (`places`, one line of `main` each) | written, a name, a parameter, a result, one of two ways, a part of a list, of a tuple, of a record, of a record made again, of a constructor, a type variable, beside and after a real, through a function value, taken by a lambda, the item and the state of a fold, the items of a map |
| the constructs (`holds`) | a type, a value of it, what is asked of the value, and the text wanted |

Each construct is built once for each back end with every place in it, and prints the same text at every
place. A new construct is a row, asked at every place; a new place is a line, asked of every construct.

Why: of the faults FINDINGS E623 to E634 and E683, nine were a construct whose cases all took its value from
one place. A case for each fault closes that fault and leaves the next pair open.

Not covered: speed and memory (tests/cases/perf); two constructs in one expression.
